USE NextOffer_Ruhani;
SELECT DATABASE();
SHOW TABLES;

DELIMITER //
DROP PROCEDURE IF EXISTS sp_submission_report//
CREATE PROCEDURE sp_submission_report()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE sid INT;
    DECLARE sname VARCHAR(100);
    DECLARE total INT;
    DECLARE accepted INT;
    DECLARE cur CURSOR FOR SELECT Student_ID, Name
        FROM STUDENT ORDER BY Student_ID;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RESIGNAL;
    DROP TEMPORARY TABLE IF EXISTS tmp_sub;
    CREATE TEMPORARY TABLE tmp_sub (Student_ID INT,
        Name VARCHAR(100), Total INT, Accepted INT);
    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO sid, sname;
        IF done=1 THEN LEAVE read_loop; END IF;
        SELECT COUNT(*), COUNT(CASE WHEN Status='Accepted' THEN 1 END)
        INTO total, accepted FROM SUBMISSION WHERE Student_ID=sid;
        INSERT INTO tmp_sub VALUES(sid,sname,total,accepted);
    END LOOP;
    CLOSE cur;
    SELECT * FROM tmp_sub ORDER BY Student_ID;
    DROP TEMPORARY TABLE tmp_sub;
END//
DELIMITER ;

DELIMITER //
DROP PROCEDURE IF EXISTS sp_roadmap_report//
CREATE PROCEDURE sp_roadmap_report()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE sid INT;
    DECLARE rname VARCHAR(150);
    DECLARE pct DECIMAL(5,2);
    DECLARE cur CURSOR FOR
        SELECT sr.Student_ID,r.Roadmap_Name,sr.Completion_Percentage
        FROM STUDENT_ROADMAP sr JOIN ROADMAP r
        ON sr.Roadmap_ID=r.Roadmap_ID;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RESIGNAL;
    DROP TEMPORARY TABLE IF EXISTS tmp_road;
    CREATE TEMPORARY TABLE tmp_road (Student_ID INT,
        Roadmap_Name VARCHAR(150), Remaining DECIMAL(5,2));
    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO sid,rname,pct;
        IF done=1 THEN LEAVE read_loop; END IF;
        INSERT INTO tmp_road VALUES(sid,rname,100-pct);
    END LOOP;
    CLOSE cur;
    SELECT * FROM tmp_road ORDER BY Student_ID;
    DROP TEMPORARY TABLE tmp_road;
END//
DELIMITER ;

DELIMITER //
DROP PROCEDURE IF EXISTS sp_add_project//
CREATE PROCEDURE sp_add_project(IN sid INT,
    IN pname VARCHAR(150), IN pstart DATE, IN pend DATE,
    OUT new_id INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN SET new_id=NULL; RESIGNAL; END;
    SET new_id=NULL;
    IF NOT EXISTS (SELECT 1 FROM STUDENT WHERE Student_ID=sid)
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Student not found';
    END IF;
    IF pname IS NULL OR TRIM(pname)='' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Name required';
    END IF;
    IF pend < pstart THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid dates';
    END IF;
    INSERT INTO PROJECT(Student_ID,Project_Name,Start_Date,End_Date)
    VALUES(sid,pname,pstart,pend);
    SET new_id=LAST_INSERT_ID();
END//
DELIMITER ;

DELIMITER //
DROP PROCEDURE IF EXISTS sp_update_roadmap//
CREATE PROCEDURE sp_update_roadmap(IN sid INT, IN rid INT,
    IN pct DECIMAL(5,2), OUT msg VARCHAR(100))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN SET msg='Update failed'; RESIGNAL; END;
    IF pct IS NULL OR pct NOT BETWEEN 0 AND 100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid percentage';
            END IF;
    IF NOT EXISTS (SELECT 1 FROM STUDENT_ROADMAP
        WHERE Student_ID=sid AND Roadmap_ID=rid) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Enrollment not found';
    END IF;
    UPDATE STUDENT_ROADMAP SET Completion_Percentage=pct,
        Completion_Status=CASE WHEN pct=0 THEN 'Not Started'
        WHEN pct=100 THEN 'Completed' ELSE 'In Progress' END
    WHERE Student_ID=sid AND Roadmap_ID=rid;
    SET msg='Roadmap updated successfully';
END//
DELIMITER ;

DELIMITER //
DROP FUNCTION IF EXISTS fn_success_rate//
CREATE FUNCTION fn_success_rate(sid INT)
RETURNS DECIMAL(5,2) NOT DETERMINISTIC READS SQL DATA
BEGIN
    DECLARE total INT;
    DECLARE accepted INT;
    IF NOT EXISTS (SELECT 1 FROM STUDENT WHERE Student_ID=sid) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Student not found';
    END IF;
    SELECT COUNT(*), COUNT(CASE WHEN Status='Accepted' THEN 1 END)
    INTO total,accepted FROM SUBMISSION WHERE Student_ID=sid;
    IF total=0 THEN RETURN 0.00; END IF;
    RETURN ROUND(accepted*100.0/total,2);
END//
DELIMITER ;

DELIMITER //
DROP FUNCTION IF EXISTS fn_project_count//
CREATE FUNCTION fn_project_count(sid INT)
RETURNS INT NOT DETERMINISTIC READS SQL DATA
BEGIN
    DECLARE total INT;
    IF NOT EXISTS (SELECT 1 FROM STUDENT WHERE Student_ID=sid) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Student not found';
    END IF;
    SELECT COUNT(*) INTO total FROM PROJECT WHERE Student_ID=sid;
    RETURN total;
END//
DELIMITER ;

DELIMITER //
DROP TRIGGER IF EXISTS trg_project_dates//
CREATE TRIGGER trg_project_dates BEFORE INSERT ON PROJECT
FOR EACH ROW
BEGIN
    IF NEW.End_Date < NEW.Start_Date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Project end date cannot precede start date';
    END IF;
END//
DELIMITER ;

DELIMITER //
DROP TRIGGER IF EXISTS trg_roadmap_status//
CREATE TRIGGER trg_roadmap_status BEFORE UPDATE ON STUDENT_ROADMAP
FOR EACH ROW
BEGIN
    IF NEW.Completion_Percentage IS NULL OR
        NEW.Completion_Percentage NOT BETWEEN 0 AND 100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid percentage';
    END IF;
    SET NEW.Completion_Status=CASE
        WHEN NEW.Completion_Percentage=0 THEN 'Not Started'
        WHEN NEW.Completion_Percentage=100 THEN 'Completed'
        ELSE 'In Progress' END;
END//
DELIMITER ;

CALL sp_submission_report();
CALL sp_roadmap_report();

START TRANSACTION;
CALL sp_add_project(101,'Portfolio Website','2026-12-01',NULL,@id);
SELECT @id AS New_Project_ID;
SELECT * FROM PROJECT WHERE Project_ID=@id;
ROLLBACK;

START TRANSACTION;
CALL sp_update_roadmap(101,601,100,@msg);
SELECT @msg AS Result;
SELECT * FROM STUDENT_ROADMAP WHERE Student_ID=101;
ROLLBACK;

SELECT fn_success_rate(101) AS Success_Percentage;
SELECT fn_project_count(101) AS Total_Projects;

START TRANSACTION;
INSERT INTO PROJECT(Student_ID,Project_Name,Start_Date,End_Date)
VALUES(101,'Date Test','2026-12-01','2026-12-05');
SELECT * FROM PROJECT WHERE Project_Name='Date Test';
ROLLBACK;

START TRANSACTION;
UPDATE STUDENT_ROADMAP SET Completion_Percentage=100
WHERE Student_ID=101 AND Roadmap_ID=601;
SELECT * FROM STUDENT_ROADMAP WHERE Student_ID=101;
ROLLBACK;

