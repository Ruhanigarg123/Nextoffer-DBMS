CREATE DATABASE IF NOT EXISTS nextoffer;
USE nextoffer;
 
CREATE TABLE STUDENT (
  Student_ID INT AUTO_INCREMENT PRIMARY KEY,
  Name VARCHAR(100) NOT NULL,
  Email VARCHAR(150) NOT NULL UNIQUE,
  Date_of_Birth DATE NOT NULL,
  Registration_Date DATE NOT NULL,
  House_No VARCHAR(30), Street VARCHAR(100), City VARCHAR(80),
  State VARCHAR(80), Pincode VARCHAR(10),
  CONSTRAINT chk_registration_date CHECK (Registration_Date <= CURRENT_DATE)
);
 
CREATE TABLE STUDENT_PHONE (
  Student_ID INT NOT NULL,
  Phone VARCHAR(20) NOT NULL,
  PRIMARY KEY (Student_ID, Phone),
  FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID)
    ON UPDATE CASCADE ON DELETE CASCADE
);
 
CREATE TABLE SKILL (
  Skill_ID INT AUTO_INCREMENT PRIMARY KEY,
  Skill_Name VARCHAR(100) NOT NULL UNIQUE,
  Skill_Category VARCHAR(80),
  Skill_Level ENUM('Beginner','Intermediate','Advanced') NOT NULL
);
 
CREATE TABLE STUDENT_SKILL (
  Student_ID INT NOT NULL,
  Skill_ID INT NOT NULL,
  Skill_Level ENUM('Beginner','Intermediate','Advanced') NOT NULL,
  Years_of_Experience DECIMAL(4,1) NOT NULL,
  PRIMARY KEY (Student_ID, Skill_ID),
  CHECK (Years_of_Experience >= 0),
  FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (Skill_ID) REFERENCES SKILL(Skill_ID)
    ON UPDATE CASCADE ON DELETE CASCADE
);
 
CREATE TABLE TOPIC (
  Topic_ID INT AUTO_INCREMENT PRIMARY KEY,
  Topic_Name VARCHAR(100) NOT NULL UNIQUE,
  Topic_Type VARCHAR(60),
  Description TEXT,
  Difficulty_Level ENUM('Easy','Medium','Hard') NOT NULL
);
 
CREATE TABLE QUESTION (
  Question_ID INT AUTO_INCREMENT PRIMARY KEY,
  Question_Title VARCHAR(200) NOT NULL,
  Question_Description TEXT,
  Difficulty ENUM('Easy','Medium','Hard') NOT NULL,
  Question_Type VARCHAR(60) NOT NULL,
  Expected_Output TEXT
);
 
CREATE TABLE TOPIC_QUESTION (
  Topic_ID INT NOT NULL,
  Question_ID INT NOT NULL,
  Question_Order INT NOT NULL,
  Assigned_Date DATE NOT NULL,
  PRIMARY KEY (Topic_ID, Question_ID),
  CHECK (Question_Order > 0),
  FOREIGN KEY (Topic_ID) REFERENCES TOPIC(Topic_ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (Question_ID) REFERENCES QUESTION(Question_ID)
    ON UPDATE CASCADE ON DELETE CASCADE
);
 
CREATE TABLE SUBMISSION (
  Submission_ID INT AUTO_INCREMENT PRIMARY KEY,
  Student_ID INT NOT NULL,
  Question_ID INT NOT NULL,
  Submitted_Code LONGTEXT NOT NULL,
  Programming_Language VARCHAR(50) NOT NULL,
  Submission_DateTime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  Status ENUM('Accepted','Wrong Answer','Compilation Error','Runtime Error') NOT NULL,
  Execution_Time DECIMAL(10,3),
  CHECK (Execution_Time IS NULL OR Execution_Time >= 0),
  FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (Question_ID) REFERENCES QUESTION(Question_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
);
 
CREATE TABLE ROADMAP (
  Roadmap_ID INT AUTO_INCREMENT PRIMARY KEY,
  Roadmap_Name VARCHAR(150) NOT NULL UNIQUE,
  Description TEXT,
  Duration INT NOT NULL,
  Difficulty_Level ENUM('Easy','Medium','Hard') NOT NULL,
  CHECK (Duration > 0)
);

CREATE TABLE ROADMAP_WEEK (
  Week_ID INT AUTO_INCREMENT PRIMARY KEY,
  Roadmap_ID INT NOT NULL,
  Week_Number INT NOT NULL,
  Week_Title VARCHAR(150) NOT NULL,
  Description TEXT,
  Start_Date DATE,
  End_Date DATE,
  UNIQUE (Roadmap_ID, Week_Number),
  CHECK (Week_Number > 0),
  CHECK (End_Date IS NULL OR Start_Date IS NULL OR End_Date >= Start_Date),
  FOREIGN KEY (Roadmap_ID) REFERENCES ROADMAP(Roadmap_ID)
    ON UPDATE CASCADE ON DELETE CASCADE
);
 
CREATE TABLE STUDENT_ROADMAP (
  Student_ID INT NOT NULL,
  Roadmap_ID INT NOT NULL,
  Enrollment_Date DATE NOT NULL,
  Completion_Percentage DECIMAL(5,2) NOT NULL,
  Completion_Status ENUM('Not Started','In Progress','Completed') NOT NULL,
  PRIMARY KEY (Student_ID, Roadmap_ID),
  CHECK (Completion_Percentage BETWEEN 0 AND 100),
  FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (Roadmap_ID) REFERENCES ROADMAP(Roadmap_ID)
    ON UPDATE CASCADE ON DELETE CASCADE
);
 
CREATE TABLE MOCK_INTERVIEW (
  Interview_ID INT AUTO_INCREMENT PRIMARY KEY,
  Interview_Name VARCHAR(150) NOT NULL,
  Interview_Type VARCHAR(60) NOT NULL,
  Duration INT NOT NULL,
  Total_Questions INT NOT NULL,
  Passing_Percentage DECIMAL(5,2) NOT NULL,
  CHECK (Duration > 0),
  CHECK (Total_Questions > 0),
  CHECK (Passing_Percentage BETWEEN 0 AND 100)
);
 
CREATE TABLE INTERVIEW_QUESTION (
  Interview_Question_ID INT AUTO_INCREMENT PRIMARY KEY,
  Question_Text TEXT NOT NULL,
  Answer TEXT,
  Difficulty ENUM('Easy','Medium','Hard') NOT NULL,
  Question_Type VARCHAR(60) NOT NULL
);
 
CREATE TABLE MOCK_INTERVIEW_QUESTION (
  Interview_ID INT NOT NULL,
  Interview_Question_ID INT NOT NULL,
  Question_Order INT NOT NULL,
  Marks DECIMAL(6,2) NOT NULL,
  PRIMARY KEY (Interview_ID, Interview_Question_ID),
  CHECK (Question_Order > 0),
  CHECK (Marks >= 0),
  FOREIGN KEY (Interview_ID) REFERENCES MOCK_INTERVIEW(Interview_ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (Interview_Question_ID) REFERENCES INTERVIEW_QUESTION(Interview_Question_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
);
 
CREATE TABLE INTERVIEW_ATTEMPT (
  Attempt_ID INT AUTO_INCREMENT PRIMARY KEY,
  Student_ID INT NOT NULL,
  Interview_ID INT NOT NULL,
  Attempt_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  Score DECIMAL(8,2) NOT NULL,
  Percentage DECIMAL(5,2) NOT NULL,
  Result ENUM('Passed','Failed') NOT NULL,
  Time_Taken INT NOT NULL,
  CHECK (Score >= 0),
  CHECK (Percentage BETWEEN 0 AND 100),
  CHECK (Time_Taken >= 0),
  FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (Interview_ID) REFERENCES MOCK_INTERVIEW(Interview_ID)
    ON UPDATE CASCADE ON DELETE CASCADE
);
 
CREATE TABLE PROJECT (
  Project_ID INT AUTO_INCREMENT PRIMARY KEY,
  Student_ID INT NOT NULL,
  Project_Name VARCHAR(150) NOT NULL,
  Description TEXT,
  Start_Date DATE,
  End_Date DATE,
  Project_URL VARCHAR(255),
  CHECK (End_Date IS NULL OR Start_Date IS NULL OR End_Date >= Start_Date),
  FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID)
    ON UPDATE CASCADE ON DELETE CASCADE
);
 
CREATE TABLE PROGRESS (
  Progress_ID INT AUTO_INCREMENT PRIMARY KEY,
  Student_ID INT NOT NULL UNIQUE,
  Completion_Percentage DECIMAL(5,2) NOT NULL,
  Completed_Date DATE,
  Current_Streak INT NOT NULL DEFAULT 0,
  Last_Practice_Date DATE,
  Status ENUM('Not Started','In Progress','Completed') NOT NULL,
  CHECK (Completion_Percentage BETWEEN 0 AND 100),
  CHECK (Current_Streak >= 0),
  FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID)
    ON UPDATE CASCADE ON DELETE CASCADE
);
