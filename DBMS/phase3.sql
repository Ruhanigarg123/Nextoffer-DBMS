

CREATE DATABASE IF NOT EXISTS NextOffer_Ruhani;
USE NextOffer_Ruhani;

CREATE TABLE STUDENT (
 Student_ID INT AUTO_INCREMENT PRIMARY KEY, Name VARCHAR(100) NOT NULL,
 Email VARCHAR(150) NOT NULL UNIQUE, Date_of_Birth DATE NOT NULL,
 Registration_Date DATE NOT NULL, House_No VARCHAR(30), Street VARCHAR(100),
 City VARCHAR(80), State VARCHAR(80), Pincode VARCHAR(10)
);
CREATE TABLE STUDENT_PHONE (
 Student_ID INT NOT NULL, Phone VARCHAR(20) NOT NULL,
 PRIMARY KEY (Student_ID, Phone),
 FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID) ON UPDATE CASCADE ON DELETE CASCADE
);
CREATE TABLE SKILL (
 Skill_ID INT AUTO_INCREMENT PRIMARY KEY, Skill_Name VARCHAR(100) NOT NULL UNIQUE,
 Skill_Category VARCHAR(80), Skill_Level ENUM('Beginner','Intermediate','Advanced') NOT NULL
);
CREATE TABLE STUDENT_SKILL (
 Student_ID INT NOT NULL, Skill_ID INT NOT NULL,
 Skill_Level ENUM('Beginner','Intermediate','Advanced') NOT NULL,
 Years_of_Experience DECIMAL(4,1) NOT NULL DEFAULT 0,
 PRIMARY KEY (Student_ID, Skill_ID), CHECK (Years_of_Experience >= 0),
 FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID) ON UPDATE CASCADE ON DELETE CASCADE,
 FOREIGN KEY (Skill_ID) REFERENCES SKILL(Skill_ID) ON UPDATE CASCADE ON DELETE CASCADE
);
CREATE TABLE TOPIC (
 Topic_ID INT AUTO_INCREMENT PRIMARY KEY, Topic_Name VARCHAR(100) NOT NULL UNIQUE,
 Topic_Type VARCHAR(60), Description TEXT, Difficulty_Level ENUM('Easy','Medium','Hard') NOT NULL
);
CREATE TABLE QUESTION (
 Question_ID INT AUTO_INCREMENT PRIMARY KEY, Question_Title VARCHAR(200) NOT NULL,
 Question_Description TEXT, Difficulty ENUM('Easy','Medium','Hard') NOT NULL,
 Question_Type VARCHAR(60) NOT NULL, Expected_Output TEXT
);
CREATE TABLE TOPIC_QUESTION (
 Topic_ID INT NOT NULL, Question_ID INT NOT NULL, Question_Order INT NOT NULL,
 Assigned_Date DATE NOT NULL, PRIMARY KEY (Topic_ID, Question_ID),
 UNIQUE (Topic_ID, Question_Order), CHECK (Question_Order > 0),
 FOREIGN KEY (Topic_ID) REFERENCES TOPIC(Topic_ID) ON UPDATE CASCADE ON DELETE CASCADE,
 FOREIGN KEY (Question_ID) REFERENCES QUESTION(Question_ID) ON UPDATE CASCADE ON DELETE CASCADE
);
CREATE TABLE SUBMISSION (
 Submission_ID INT AUTO_INCREMENT PRIMARY KEY, Student_ID INT NOT NULL, Question_ID INT NOT NULL,
 Submitted_Code LONGTEXT NOT NULL, Programming_Language VARCHAR(50) NOT NULL,
 Submission_DateTime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 Status ENUM('Accepted','Wrong Answer','Compilation Error','Runtime Error') NOT NULL,
 Execution_Time DECIMAL(10,3), CHECK (Execution_Time IS NULL OR Execution_Time >= 0),
 FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
 FOREIGN KEY (Question_ID) REFERENCES QUESTION(Question_ID) ON UPDATE CASCADE ON DELETE RESTRICT
);
CREATE TABLE ROADMAP (
 Roadmap_ID INT AUTO_INCREMENT PRIMARY KEY, Roadmap_Name VARCHAR(150) NOT NULL UNIQUE,
 Description TEXT, Duration INT NOT NULL, Difficulty_Level ENUM('Easy','Medium','Hard') NOT NULL,
 CHECK (Duration > 0)
);
CREATE TABLE ROADMAP_WEEK (
 Week_ID INT AUTO_INCREMENT PRIMARY KEY, Roadmap_ID INT NOT NULL, Week_Number INT NOT NULL,
 Week_Title VARCHAR(150) NOT NULL, Description TEXT, Start_Date DATE, End_Date DATE,
 UNIQUE (Roadmap_ID, Week_Number), CHECK (Week_Number > 0),
 CHECK (End_Date IS NULL OR Start_Date IS NULL OR End_Date >= Start_Date),
 FOREIGN KEY (Roadmap_ID) REFERENCES ROADMAP(Roadmap_ID) ON UPDATE CASCADE ON DELETE CASCADE
);
CREATE TABLE STUDENT_ROADMAP (
 Student_ID INT NOT NULL, Roadmap_ID INT NOT NULL, Enrollment_Date DATE NOT NULL,
 Completion_Percentage DECIMAL(5,2) NOT NULL DEFAULT 0,
 Completion_Status ENUM('Not Started','In Progress','Completed') NOT NULL,
 PRIMARY KEY (Student_ID, Roadmap_ID), CHECK (Completion_Percentage BETWEEN 0 AND 100),
 FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID) ON UPDATE CASCADE ON DELETE CASCADE,
 FOREIGN KEY (Roadmap_ID) REFERENCES ROADMAP(Roadmap_ID) ON UPDATE CASCADE ON DELETE CASCADE
);
CREATE TABLE MOCK_INTERVIEW (
 Interview_ID INT AUTO_INCREMENT PRIMARY KEY, Interview_Name VARCHAR(150) NOT NULL,
 Interview_Type VARCHAR(60) NOT NULL, Duration INT NOT NULL, Total_Questions INT NOT NULL,
 Passing_Percentage DECIMAL(5,2) NOT NULL, CHECK (Duration > 0), CHECK (Total_Questions > 0),
 CHECK (Passing_Percentage BETWEEN 0 AND 100)
);
CREATE TABLE INTERVIEW_QUESTION (
 Interview_Question_ID INT AUTO_INCREMENT PRIMARY KEY, Question_Text TEXT NOT NULL,
 Answer TEXT, Difficulty ENUM('Easy','Medium','Hard') NOT NULL, Question_Type VARCHAR(60) NOT NULL
);
CREATE TABLE MOCK_INTERVIEW_QUESTION (
 Interview_ID INT NOT NULL, Interview_Question_ID INT NOT NULL, Question_Order INT NOT NULL,
 Marks DECIMAL(6,2) NOT NULL, PRIMARY KEY (Interview_ID, Interview_Question_ID),
 UNIQUE (Interview_ID, Question_Order), CHECK (Question_Order > 0), CHECK (Marks >= 0),
 FOREIGN KEY (Interview_ID) REFERENCES MOCK_INTERVIEW(Interview_ID) ON UPDATE CASCADE ON DELETE CASCADE,
 FOREIGN KEY (Interview_Question_ID) REFERENCES INTERVIEW_QUESTION(Interview_Question_ID) ON UPDATE CASCADE ON DELETE RESTRICT
);
CREATE TABLE INTERVIEW_ATTEMPT (
 Attempt_ID INT AUTO_INCREMENT PRIMARY KEY, Student_ID INT NOT NULL, Interview_ID INT NOT NULL,
 Attempt_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, Score DECIMAL(8,2) NOT NULL,
 Percentage DECIMAL(5,2) NOT NULL, Result ENUM('Passed','Failed') NOT NULL, Time_Taken INT NOT NULL,
 CHECK (Score >= 0), CHECK (Percentage BETWEEN 0 AND 100), CHECK (Time_Taken >= 0),
 FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID) ON UPDATE CASCADE ON DELETE CASCADE,
 FOREIGN KEY (Interview_ID) REFERENCES MOCK_INTERVIEW(Interview_ID) ON UPDATE CASCADE ON DELETE CASCADE
);
CREATE TABLE PROJECT (
 Project_ID INT AUTO_INCREMENT PRIMARY KEY, Student_ID INT NOT NULL,
 Project_Name VARCHAR(150) NOT NULL, Description TEXT, Start_Date DATE, End_Date DATE,
 Project_URL VARCHAR(255), CHECK (End_Date IS NULL OR Start_Date IS NULL OR End_Date >= Start_Date),
 FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID) ON UPDATE CASCADE ON DELETE CASCADE
);
CREATE TABLE PROGRESS (
 Progress_ID INT AUTO_INCREMENT PRIMARY KEY, Student_ID INT NOT NULL UNIQUE,
 Completion_Percentage DECIMAL(5,2) NOT NULL, Completed_Date DATE,
 Current_Streak INT NOT NULL DEFAULT 0, Last_Practice_Date DATE,
 Status ENUM('Not Started','In Progress','Completed') NOT NULL,
 CHECK (Completion_Percentage BETWEEN 0 AND 100), CHECK (Current_Streak >= 0),
 FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID) ON UPDATE CASCADE ON DELETE CASCADE
);


INSERT INTO STUDENT VALUES
(101,'Mehak Sharma','mehak.sharma@example.com','2005-02-11','2026-08-10','21B','Urban Estate','Patiala','Punjab','147002'),
(102,'Arjun Singh','arjun.singh@example.com','2004-11-19','2026-08-12','8','Leela Bhawan Road','Patiala','Punjab','147001'),
(103,'Ishita Verma','ishita.verma@example.com','2005-05-26','2026-08-15','14','Tripuri','Patiala','Punjab','147003');
INSERT INTO STUDENT_PHONE VALUES (101,'9815101101'),(101,'9815101102'),(102,'9815102202'),(103,'9815103303');
INSERT INTO SKILL VALUES
(201,'Java','Programming Language','Intermediate'),(202,'React','Frontend Development','Beginner'),
(203,'MySQL','Database','Intermediate'),(204,'Python','Programming Language','Advanced');
INSERT INTO STUDENT_SKILL VALUES
(101,201,'Intermediate',1.0),(101,203,'Intermediate',0.8),(102,202,'Beginner',0.5),
(102,203,'Beginner',0.4),(103,204,'Advanced',1.5),(103,201,'Intermediate',0.7);
INSERT INTO TOPIC VALUES
(301,'Java OOP','Programming','Classes, objects and inheritance practice','Medium'),
(302,'Frontend Basics','Web Development','HTML, CSS and React fundamentals','Easy'),
(303,'Database Queries','Database','Filtering, grouping and joining records','Medium');
INSERT INTO QUESTION VALUES
(401,'Student Grade','Calculate grade from a given score','Easy','Coding','A'),
(402,'Array Rotation','Rotate an integer array by one position','Medium','Coding','[2,3,1]'),
(403,'SQL Department Count','Count students in each department','Medium','SQL','Department-wise count'),
(404,'React Props','Pass a value from parent to child component','Easy','Conceptual','Child receives prop');
INSERT INTO TOPIC_QUESTION VALUES
(301,401,1,'2026-08-18'),(301,402,2,'2026-08-18'),(303,403,1,'2026-08-19'),(302,404,1,'2026-08-20');
INSERT INTO SUBMISSION VALUES
(501,101,401,'if(score >= 90) grade = "A";','Java','2026-08-21 09:15:00','Accepted',0.018),
(502,102,404,'function Child(props) { return props.value; }','JavaScript','2026-08-21 10:20:00','Accepted',0.024),
(503,103,402,'rotateArray(arr);','Java','2026-08-22 11:05:00','Wrong Answer',0.031),
(504,101,403,'SELECT department, COUNT(*) FROM students GROUP BY department;','SQL','2026-08-22 12:30:00','Accepted',0.012);
INSERT INTO ROADMAP VALUES
(601,'Full Stack Foundation','A guided plan for frontend, backend and database basics',45,'Medium'),
(602,'Coding Interview Track','Practice core programming and problem solving',60,'Hard');
INSERT INTO ROADMAP_WEEK VALUES
(611,601,1,'Web Fundamentals','HTML, CSS and JavaScript revision','2026-08-17','2026-08-23'),
(612,601,2,'React Components','Props, state and component lifecycle','2026-08-24','2026-08-30'),
(613,602,1,'Arrays and Strings','Solve basic array and string problems','2026-08-17','2026-08-23');
INSERT INTO STUDENT_ROADMAP VALUES
(101,601,'2026-08-17',40.00,'In Progress'),(102,601,'2026-08-18',20.00,'In Progress'),
(103,602,'2026-08-19',65.00,'In Progress');
INSERT INTO MOCK_INTERVIEW VALUES
(701,'Core CS Assessment','Technical',35,4,60.00),(702,'Frontend Screening','Technical',25,3,65.00);
INSERT INTO INTERVIEW_QUESTION VALUES
(711,'What is encapsulation in Java?','Wrapping data and methods into one unit and controlling access.','Easy','Java'),
(712,'What is the virtual DOM?','A lightweight representation of the real DOM used by React.','Medium','React'),
(713,'What is a foreign key?','A column that references a candidate key in another table.','Easy','DBMS'),
(714,'Explain method overloading.','Same method name with different parameter lists.','Medium','Java');
INSERT INTO MOCK_INTERVIEW_QUESTION VALUES
(701,711,1,5.00),(701,713,2,5.00),(701,714,3,5.00),(702,712,1,10.00);
INSERT INTO INTERVIEW_ATTEMPT VALUES
(801,101,701,'2026-08-24 14:00:00',12.00,80.00,'Passed',1650),
(802,102,702,'2026-08-24 15:30:00',5.00,50.00,'Failed',1400),
(803,103,701,'2026-08-25 10:00:00',14.00,93.33,'Passed',1500);
INSERT INTO PROJECT VALUES
(901,101,'Campus Event Portal','A portal to manage university events and registrations','2026-07-01','2026-08-05','https://example.com/campus-event'),
(902,102,'Recipe Finder','A frontend app to search and save recipes','2026-07-15','2026-08-12','https://example.com/recipe-finder'),
(903,103,'Study Planner','A planner for tracking daily study goals','2026-08-01',NULL,'https://example.com/study-planner');
INSERT INTO PROGRESS VALUES
(1001,101,58.00,NULL,6,'2026-08-25','In Progress'),
(1002,102,32.00,NULL,3,'2026-08-24','In Progress'),
(1003,103,76.00,NULL,9,'2026-08-25','In Progress');



SELECT Student_ID, Name, Email, City FROM STUDENT ORDER BY Name;

SELECT st.Name, sk.Skill_Name, ss.Skill_Level, ss.Years_of_Experience
FROM STUDENT_SKILL ss JOIN STUDENT st ON st.Student_ID=ss.Student_ID
JOIN SKILL sk ON sk.Skill_ID=ss.Skill_ID ORDER BY st.Name, sk.Skill_Name;

SELECT tp.Topic_Name, q.Question_Title, tq.Question_Order, q.Difficulty
FROM TOPIC_QUESTION tq JOIN TOPIC tp ON tp.Topic_ID=tq.Topic_ID
JOIN QUESTION q ON q.Question_ID=tq.Question_ID ORDER BY tp.Topic_Name, tq.Question_Order;

SELECT sub.Submission_ID, st.Name, q.Question_Title, sub.Programming_Language, sub.Status, sub.Execution_Time
FROM SUBMISSION sub JOIN STUDENT st ON st.Student_ID=sub.Student_ID
JOIN QUESTION q ON q.Question_ID=sub.Question_ID ORDER BY sub.Submission_DateTime DESC;

SELECT st.Name, rm.Roadmap_Name, sr.Completion_Percentage, sr.Completion_Status
FROM STUDENT_ROADMAP sr JOIN STUDENT st ON st.Student_ID=sr.Student_ID
JOIN ROADMAP rm ON rm.Roadmap_ID=sr.Roadmap_ID;

SELECT st.Student_ID, st.Name FROM STUDENT st
LEFT JOIN PROJECT pr ON pr.Student_ID=st.Student_ID WHERE pr.Project_ID IS NULL;

SELECT st.Name, ROUND(AVG(ia.Percentage),2) AS Average_Percentage
FROM STUDENT st JOIN INTERVIEW_ATTEMPT ia ON ia.Student_ID=st.Student_ID
GROUP BY st.Student_ID, st.Name;

SELECT st.Name, COUNT(sub.Submission_ID) AS Accepted_Submissions
FROM STUDENT st LEFT JOIN SUBMISSION sub
ON sub.Student_ID=st.Student_ID AND sub.Status='Accepted'
GROUP BY st.Student_ID, st.Name;

SELECT mi.Interview_Name, iq.Question_Text, miq.Question_Order, miq.Marks
FROM MOCK_INTERVIEW_QUESTION miq JOIN MOCK_INTERVIEW mi ON mi.Interview_ID=miq.Interview_ID
JOIN INTERVIEW_QUESTION iq ON iq.Interview_Question_ID=miq.Interview_Question_ID
ORDER BY mi.Interview_Name, miq.Question_Order;

SELECT st.Name, pg.Completion_Percentage, pg.Current_Streak
FROM STUDENT st JOIN PROGRESS pg ON pg.Student_ID=st.Student_ID
WHERE pg.Completion_Percentage>50 ORDER BY pg.Completion_Percentage DESC;

SELECT Name FROM STUDENT WHERE Student_ID IN
(SELECT Student_ID FROM PROGRESS WHERE Completion_Percentage=(SELECT MAX(Completion_Percentage) FROM PROGRESS));

SELECT rm.Roadmap_Name, COUNT(sr.Student_ID) AS Enrolled_Students
FROM ROADMAP rm LEFT JOIN STUDENT_ROADMAP sr ON sr.Roadmap_ID=rm.Roadmap_ID
GROUP BY rm.Roadmap_ID, rm.Roadmap_Name;

SELECT st.Name, rm.Roadmap_Name, sr.Completion_Status,
       rw.Week_Number, rw.Week_Title
FROM STUDENT_ROADMAP AS sr
JOIN STUDENT AS st ON st.Student_ID = sr.Student_ID
JOIN ROADMAP AS rm ON rm.Roadmap_ID = sr.Roadmap_ID
LEFT JOIN ROADMAP_WEEK AS rw ON rw.Roadmap_ID = rm.Roadmap_ID
ORDER BY st.Student_ID, rm.Roadmap_ID, rw.Week_Number;

SELECT mi.Interview_Name, miq.Question_Order,
       iq.Question_Text, miq.Marks
FROM MOCK_INTERVIEW_QUESTION AS miq
JOIN MOCK_INTERVIEW AS mi ON mi.Interview_ID = miq.Interview_ID
JOIN INTERVIEW_QUESTION AS iq
  ON iq.Interview_Question_ID = miq.Interview_Question_ID
ORDER BY mi.Interview_ID, miq.Question_Order;

SELECT ia.Attempt_ID, st.Name, mi.Interview_Name,
       ia.Score, ia.Percentage, ia.Result
FROM INTERVIEW_ATTEMPT AS ia
JOIN STUDENT AS st ON st.Student_ID = ia.Student_ID
JOIN MOCK_INTERVIEW AS mi ON mi.Interview_ID = ia.Interview_ID
ORDER BY ia.Attempt_ID;

-- Expected: four interview-question links and three interview attempts.

-- 9.6 Optional projects and progress (LEFT JOIN keeps students without matching child rows)
SELECT st.Student_ID, st.Name, pr.Project_ID, pr.Project_Name
FROM STUDENT AS st
LEFT JOIN PROJECT AS pr ON pr.Student_ID = st.Student_ID
ORDER BY st.Student_ID, pr.Project_ID;

SELECT st.Student_ID, st.Name, pg.Progress_ID,
       pg.Completion_Percentage, pg.Current_Streak
FROM STUDENT AS st
LEFT JOIN PROGRESS AS pg ON pg.Student_ID = st.Student_ID
ORDER BY st.Student_ID;

SELECT tc.Table_Name, tc.Constraint_Type, tc.Constraint_Name,
       kcu.Ordinal_Position, kcu.Column_Name,
       kcu.Referenced_Table_Name, kcu.Referenced_Column_Name
FROM information_schema.TABLE_CONSTRAINTS AS tc
LEFT JOIN information_schema.KEY_COLUMN_USAGE AS kcu
  ON kcu.Constraint_Schema = tc.Constraint_Schema
 AND kcu.Table_Name = tc.Table_Name
 AND kcu.Constraint_Name = tc.Constraint_Name
WHERE tc.Table_Schema = DATABASE()
  AND tc.Constraint_Type IN ('PRIMARY KEY', 'UNIQUE', 'FOREIGN KEY')
ORDER BY tc.Table_Name, tc.Constraint_Type,
         tc.Constraint_Name, kcu.Ordinal_Position;
         
SELECT 'STUDENT' AS Relation_Name, COUNT(*) AS Total_Rows FROM STUDENT
UNION ALL SELECT 'STUDENT_PHONE', COUNT(*) FROM STUDENT_PHONE
UNION ALL SELECT 'SKILL', COUNT(*) FROM SKILL
UNION ALL SELECT 'STUDENT_SKILL', COUNT(*) FROM STUDENT_SKILL
UNION ALL SELECT 'TOPIC', COUNT(*) FROM TOPIC
UNION ALL SELECT 'QUESTION', COUNT(*) FROM QUESTION
UNION ALL SELECT 'TOPIC_QUESTION', COUNT(*) FROM TOPIC_QUESTION
UNION ALL SELECT 'SUBMISSION', COUNT(*) FROM SUBMISSION
UNION ALL SELECT 'ROADMAP', COUNT(*) FROM ROADMAP
UNION ALL SELECT 'ROADMAP_WEEK', COUNT(*) FROM ROADMAP_WEEK
UNION ALL SELECT 'STUDENT_ROADMAP', COUNT(*) FROM STUDENT_ROADMAP
UNION ALL SELECT 'MOCK_INTERVIEW', COUNT(*) FROM MOCK_INTERVIEW
UNION ALL SELECT 'INTERVIEW_QUESTION', COUNT(*) FROM INTERVIEW_QUESTION
UNION ALL SELECT 'MOCK_INTERVIEW_QUESTION', COUNT(*) FROM MOCK_INTERVIEW_QUESTION
UNION ALL SELECT 'INTERVIEW_ATTEMPT', COUNT(*) FROM INTERVIEW_ATTEMPT
UNION ALL SELECT 'PROJECT', COUNT(*) FROM PROJECT
UNION ALL SELECT 'PROGRESS', COUNT(*) FROM PROGRESS
ORDER BY Relation_Name;

SELECT
    (SELECT COUNT(*) FROM SUBMISSION) AS Source_Rows,
    COUNT(*) AS Joined_Rows,
    COUNT(DISTINCT sub.Submission_ID) AS Joined_Submission_IDs
FROM SUBMISSION AS sub
JOIN STUDENT AS st ON st.Student_ID = sub.Student_ID
JOIN QUESTION AS q ON q.Question_ID = sub.Question_ID;

SELECT st.Student_ID, st.Name, COUNT(*) AS Matched_Combinations
FROM STUDENT AS st
JOIN STUDENT_PHONE AS ph ON ph.Student_ID = st.Student_ID
JOIN STUDENT_SKILL AS ss ON ss.Student_ID = st.Student_ID
JOIN SKILL AS sk ON sk.Skill_ID = ss.Skill_ID
JOIN SUBMISSION AS sub ON sub.Student_ID = st.Student_ID
JOIN QUESTION AS q ON q.Question_ID = sub.Question_ID
JOIN TOPIC_QUESTION AS tq ON tq.Question_ID = q.Question_ID
JOIN TOPIC AS tp ON tp.Topic_ID = tq.Topic_ID
JOIN STUDENT_ROADMAP AS sr ON sr.Student_ID = st.Student_ID
JOIN ROADMAP AS rm ON rm.Roadmap_ID = sr.Roadmap_ID
JOIN ROADMAP_WEEK AS rw ON rw.Roadmap_ID = rm.Roadmap_ID
JOIN INTERVIEW_ATTEMPT AS ia ON ia.Student_ID = st.Student_ID
JOIN MOCK_INTERVIEW AS mi ON mi.Interview_ID = ia.Interview_ID
JOIN MOCK_INTERVIEW_QUESTION AS miq ON miq.Interview_ID = mi.Interview_ID
JOIN INTERVIEW_QUESTION AS iq
  ON iq.Interview_Question_ID = miq.Interview_Question_ID
JOIN PROJECT AS pr ON pr.Student_ID = st.Student_ID
JOIN PROGRESS AS pg ON pg.Student_ID = st.Student_ID
GROUP BY st.Student_ID, st.Name
ORDER BY st.Student_ID;

INSERT INTO STUDENT_PHONE (Student_ID, Phone) VALUES (101, '9815101101');

INSERT INTO STUDENT_PHONE (Student_ID, Phone) VALUES (999, '9815109999');

INSERT INTO TOPIC_QUESTION (Topic_ID, Question_ID, Question_Order, Assigned_Date)
VALUES (301, 403, 1, '2026-08-26');


INSERT INTO PROGRESS
(Progress_ID, Student_ID, Completion_Percentage, Current_Streak, Status)
VALUES (1900, 101, 40.00, 1, 'In Progress');


INSERT INTO TOPIC_QUESTION (Topic_ID, Question_ID, Question_Order, Assigned_Date)
VALUES (301, 404, 0, '2026-08-26');


SHOW TABLES;
DESCRIBE STUDENT;

DESCRIBE STUDENT_SKILL;
SELECT COUNT(*) AS Total_Students FROM STUDENT;
SELECT COUNT(*) AS Total_Tables FROM information_schema.tables WHERE table_schema=DATABASE();


