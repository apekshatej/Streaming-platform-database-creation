-- Create the database
CREATE DATABASE OTT;
GO
 
-- Use the newly created database
USE OTT;
GO


-- Country Table
CREATE TABLE dbo.Country (
    country_id INT IDENTITY(1,1) PRIMARY KEY,
    country_name VARCHAR(255) NOT NULL UNIQUE,
    region VARCHAR(100) );
-- Director Table
CREATE TABLE dbo.Director (
    director_id INT IDENTITY(1,1) PRIMARY KEY,
    director_name VARCHAR(255) NOT NULL,
    total_shows_directed INT );
-- Platform Table
CREATE TABLE dbo.Platform (
    platform_id INT IDENTITY(1,1) PRIMARY KEY,
    platform_name VARCHAR(255) NOT NULL UNIQUE,
    platform_focus VARCHAR(255) );

	INSERT INTO dbo.Platform (platform_name, platform_focus)
VALUES 
    ('Netflix', 'Originals'),
    ('Amazon', 'Sports'),
    ('Disney', 'Kids');

-- Genre Table
CREATE TABLE dbo.Genre (
    genre_id INT PRIMARY KEY,
    genre_name VARCHAR(255) NOT NULL UNIQUE);


INSERT INTO dbo.Genre (genre_id, genre_name)
VALUES 
    (1, 'Comedy'), (2, 'International'), (3, 'Animation'), (4, 'Family'), 
    (5, 'Documentary'), (6, 'Horror'), (7, 'Coming of Age'), (8, 'Mix'), 
    (9, 'Drama'), (10, 'Animals & Nature'), (11, 'Western'), (12, 'Biographical'), 
    (13, 'Action & Adventure'), (14, 'Crime'), (15, 'Anime'), (16, 'Romance'), 
    (17, 'Entertainment'), (18, 'Teen'), (19, 'Movies'), (20, 'Kids'), 
    (21, 'Thrillers'), (22, 'Superhero'), (23, 'Stand-Up Comedy'), (24, 'Science Fiction'), 
    (25, 'Independent'), (26, 'British'), (27, 'Korean'), (28, 'Arts'), (29, 'Culture'), 
    (30, 'Classic & Cult'), (31, 'Music & Musicals'), (32, 'Historical'), (33, 'Arthouse'), 
    (34, 'Mysteries'), (35, 'LGBTQ'), (36, 'Action'), (37, 'Adventure'), (38, 'Sports'), 
    (39, 'Survival'), (40, 'Buddy'), (41, 'Fantasy'), (42, 'Children & Family Movies'), 
    (43, 'Suspense'), (44, 'Concert Film'), (45, 'Military and War'), 
    (46, 'Science & Nature'), (47, 'Spy/Espionage'), (48, 'Faith & Spirituality'), (49, 'Reality TV');


	select*from genre;

-- Show Table
CREATE TABLE dbo.Show (
    show_id INT IDENTITY(1,1) PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    studio VARCHAR(255) ,
    release_year INT ,
    rating VARCHAR(255) ,
    language VARCHAR(255) ,
    platform_id INT NOT NULL,
    FOREIGN KEY (platform_id) REFERENCES dbo.Platform(platform_id) ON DELETE CASCADE);
-- Show_Country 
CREATE TABLE dbo.Show_Country (
    show_country_id INT IDENTITY(1,1) PRIMARY KEY,
    country_id INT NOT NULL,
    show_id INT NOT NULL,
    FOREIGN KEY (country_id) REFERENCES dbo.Country(country_id),
    FOREIGN KEY (show_id) REFERENCES dbo.Show(show_id),
    UNIQUE (show_id, country_id));
-- Show_Director 
CREATE TABLE dbo.Show_Director (
    show_director_id INT IDENTITY(1,1) PRIMARY KEY,
    director_id INT NOT NULL,
    show_id INT NOT NULL,
    FOREIGN KEY (director_id) REFERENCES dbo.Director(director_id),
    FOREIGN KEY (show_id) REFERENCES dbo.Show(show_id),
    UNIQUE (show_id, director_id));
-- Show_Genre 
CREATE TABLE dbo.Show_Genre (
    show_genre_id INT IDENTITY(1,1) PRIMARY KEY,
    genre_id INT NOT NULL,
    show_id INT NOT NULL,
    FOREIGN KEY (genre_id) REFERENCES dbo.Genre(genre_id),
    FOREIGN KEY (show_id) REFERENCES dbo.Show(show_id),
    UNIQUE (show_id, genre_id));


-- Movies_Duration (Specialization of Show)
CREATE TABLE dbo.Movies_Duration (
    show_id INT PRIMARY KEY,
    duration_minutes INT NOT NULL,
    FOREIGN KEY (show_id) REFERENCES dbo.Show(show_id) ON DELETE CASCADE);

-- TV_Shows_Seasons (Specialization of Show)
CREATE TABLE dbo.TV_Shows_Seasons (
    show_id INT PRIMARY KEY,
    seasons INT NOT NULL,
    FOREIGN KEY (show_id) REFERENCES dbo.Show(show_id) ON DELETE CASCADE);

-- Platform Metrics (Historical Platform Data)
CREATE TABLE dbo.Platform_Metrics (
    platform_metrics_id INT IDENTITY(1,1) PRIMARY KEY,
    platform_id INT NOT NULL,
    original_content_percentage DECIMAL(5,2) NOT NULL,
    max_streams_per_account INT NOT NULL,
    effective_date DATETIME NOT NULL,
    FOREIGN KEY (platform_id) REFERENCES dbo.Platform(platform_id),
    UNIQUE (platform_id, effective_date));

SELECT* from movies;
SELECT* from tv;
SELECT* from showcountry;
SELECT* from ShowDirectr;
SELECT* from ShowGenre;

SELECT* from Show1;
SELECT* from Country;
SELECT* from Director;
SELECT* from Platform;
SELECT* from Genre;
SELECT* from Platform_Metrics;

INSERT INTO dbo.Platform_Metrics (platform_id, original_content_percentage, max_streams_per_account, effective_date)
VALUES 
    (1, 45.00, 4, '2025-01-01'),
    (2, 30.00, 3, '2025-01-01'),
    (3, 55.00, 4, '2025-01-01'),
    (1, 35.00, 4, '2024-01-01'),
    (2, 20.00, 3, '2024-01-01'),
    (3, 50.00, 4, '2024-01-01');


--Retrieve all shows released after 2020
SELECT title, release_year, rating, language
FROM dbo.Show1
WHERE release_year > 2020;
	
--Count the number of shows per platform
SELECT p.platform_name, COUNT(s.show_id) AS total_shows
FROM dbo.Show1 s
JOIN dbo.Platform p ON s.platform_id = p.platform_id
GROUP BY p.platform_name
ORDER BY total_shows DESC;


--Get the number of shows available per country
SELECT c.country_name, COUNT(sc.show_id) AS total_shows
FROM dbo.showcountry sc
JOIN dbo.Country c ON sc.country_id = c.country_id
GROUP BY c.country_name
ORDER BY total_shows DESC;


--Query 3: Count of shows per genre
SELECT g.genre_name, COUNT(sg.show_id) AS total_shows
FROM dbo.Genre g
JOIN dbo.ShowGenre sg ON g.genre_id = sg.genre_id
GROUP BY g.genre_name
ORDER BY total_shows DESC;



--Top Movie genres in US by Number of Shows
SELECT top 5 g.genre_name, COUNT(s.show_id) AS total_shows
FROM dbo.Genre g
JOIN dbo.ShowGenre sg ON g.genre_id = sg.genre_id
JOIN dbo.Show1 s ON sg.show_id = s.show_id
JOIN dbo.ShowCountry sc ON s.show_id = sc.show_id
JOIN dbo.Country c ON sc.country_id = c.country_id
JOIN dbo.Movies m ON s.show_id = m.show_id  -- Ensures only movies are considered
WHERE c.country_name = 'United States'
GROUP BY g.genre_name
ORDER BY total_shows DESC;



--Stand-Up Comedies on Netflix
SELECT s.title, s.release_year, s.rating, s.language
FROM dbo.Show1 s
JOIN dbo.ShowGenre sg ON s.show_id = sg.show_id
JOIN dbo.Genre g ON sg.genre_id = g.genre_id
JOIN dbo.Platform p ON s.platform_id = p.platform_id
WHERE g.genre_name = 'Stand-Up Comedy'
AND p.platform_name = 'Netflix'
ORDER BY s.release_year DESC;


-- Most Popular Movie Genres
SELECT top 5
    g.genre_name AS Movie_Genre, 
    CAST(ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.Show1 s WHERE s.show_id IN (SELECT show_id FROM dbo.Movies)), 1) AS DECIMAL(10,1)) AS Percentage
FROM dbo.Show1 s
JOIN dbo.ShowGenre sg ON s.show_id = sg.show_id
JOIN dbo.Genre g ON sg.genre_id = g.genre_id
WHERE s.show_id IN (SELECT show_id FROM dbo.Movies)
GROUP BY g.genre_name
ORDER BY Percentage DESC;
-- Most Popular TV Show Genres
SELECT top 5
    g.genre_name AS TV_Genre, 
    CAST(ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.Show1 s WHERE s.show_id IN (SELECT show_id FROM dbo.tv)), 1) AS DECIMAL(10,1)) AS Percentage
FROM dbo.Show1 s
JOIN dbo.ShowGenre sg ON s.show_id = sg.show_id
JOIN dbo.Genre g ON sg.genre_id = g.genre_id
WHERE s.show_id IN (SELECT show_id FROM dbo.tv)
GROUP BY g.genre_name
ORDER BY Percentage DESC;



select* from showdirectr;
ALTER TABLE dbo.showdirectr ADD director_id INT;

UPDATE dbo.showdirectr
SET director_id = d.director_id
FROM dbo.showdirectr sd
JOIN dbo.Director d ON sd.director_name = d.director_name;

--Fetch directors and the number of shows they directed
SELECT d.director_name, COUNT(sd.show_id) AS total_shows_directed
FROM dbo.Director d
JOIN dbo.ShowDirectr sd ON d.director_id = sd.director_id
GROUP BY d.director_name
ORDER BY total_shows_directed DESC;

--Lists the number of shows each director has on each platform.
SELECT d.director_name, p.platform_name, COUNT(sd.show_id) AS total_shows
FROM dbo.Director d
JOIN dbo.ShowDirectr sd ON d.director_id = sd.director_id
JOIN dbo.Show1 s ON sd.show_id = s.show_id
JOIN dbo.Platform p ON s.platform_id = p.platform_id
GROUP BY d.director_name, p.platform_name
ORDER BY total_shows DESC;

--number of shows available per genre on Disney
SELECT g.genre_name, COUNT(sg.show_id) AS total_shows_on_Disney
FROM dbo.Genre g
JOIN dbo.ShowGenre sg ON g.genre_id = sg.genre_id
JOIN dbo.Show1 s ON sg.show_id = s.show_id
JOIN dbo.Platform p ON s.platform_id = p.platform_id
WHERE p.platform_name = 'Disney'  -- Filters only Disney platform
GROUP BY g.genre_name
ORDER BY total_shows_on_Disney DESC;


--Top Movie Directors in India by Number of Shows
SELECT d.director_name, COUNT(s.show_id) AS total_movies, total_shows_directed AS Director_experience_by_number_of_shows
FROM dbo.Director d
JOIN dbo.ShowDirectr sd ON d.director_id = sd.director_id
JOIN dbo.Show1 s ON sd.show_id = s.show_id
JOIN dbo.ShowCountry sc ON s.show_id = sc.show_id
JOIN dbo.Country c ON sc.country_id = c.country_id
WHERE c.country_name = 'India'
AND s.show_id IN (SELECT show_id FROM dbo.Movies) -- Ensuring it's a movie
GROUP BY d.director_name, total_shows_directed
ORDER BY total_shows_directed DESC;

--Query 5: Insert a new show
INSERT INTO dbo.Show1 (show_id, type, title, studio, release_year, rating, language, platform_id)
VALUES ('4546', 'TV Show','Stranger Things', 'Netflix', 2016, 'TV-14', 'English', '5')

--Query 6: Insert a new country
INSERT INTO dbo.Country (country_name, region)
VALUES ('Netherland', 'Europe');

--Query 7: Insert a new genre
INSERT INTO dbo.Genre (genre_id, genre_name)
VALUES ('66','literary fiction');
select * from genre;

--Query 8: Insert a new director
INSERT INTO dbo.Director (director_name, total_shows_directed)
VALUES ('Christopher Nolan', 10);
select * from director; 

--Query 9: Insert a new platform
INSERT INTO dbo.Platform ( platform_name, platform_focus)
VALUES ('HBO', 'TV Shows');
SELECT * from platform;
UPDATE dbo.Platform
SET platform_focus = 'Originals'
WHERE platform_name = 'HBO';


DELETE FROM dbo.Show1
WHERE title = 'Stranger Things';

-- Most Experienced Directors by Number of Shows Directed on Each Platform
SELECT 
    d.director_name, 
    p.platform_name, 
    total_shows_directed
FROM dbo.Director d
JOIN dbo.ShowDirectr sd ON d.director_id = sd.director_id
JOIN dbo.Show1 s ON sd.show_id = s.show_id
JOIN dbo.Platform p ON s.platform_id = p.platform_id
GROUP BY d.director_name, p.platform_name, total_shows_directed
ORDER BY total_shows_directed DESC;
