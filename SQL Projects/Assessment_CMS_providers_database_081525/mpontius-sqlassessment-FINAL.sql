-- 1) The poetry in this database is the work of children in grades 1 through 5.
-- a. How many poets from each grade are represented in the data?

SELECT grade_id AS grade,
	COUNT(name) AS poets_by_grade
FROM author
GROUP BY grade_id
ORDER BY grade;

--	-- Grade 1:	623
	-- Grade 3:	2344
	-- Grade 5:	3464
	-- Grade 4:	3288
	-- Grade 2:	1437

-- b. How many of the poets in each grade are Male and how many are Female? Only return the poets identified as Male or Female.

SELECT grade_id AS grade, 
	g.name AS gender, 
	COUNT(a.name) AS poet_count_by_grade
FROM author AS a
JOIN gender AS g
ON a.gender_id = g.id
WHERE g.name IN ('Male','Female')
GROUP BY grade_id, g.name
ORDER BY g.name, grade_id;

-- --	Grade 1:	"Female"	243
-- 		Grade 2:	"Female"	605
-- 		Grade 3:	"Female"	948
-- 		Grade 4:	"Female"	1241
-- 		Grade 5:	"Female"	1294
-- 		Grade 1:	"Male"		163
-- 		Grade 2:	"Male"		412
-- 		Grade 3:	"Male"		577
-- 		Grade 4:	"Male"		723
-- 		Grade 5:	"Male"		757

-- c. Briefly describe the trend you see across grade levels.

--		Generally speaking, it seems more girls than boys are initially interested in 			submitting poetry. The amount of students submitting poems tapers off as the grade 		levels increase.


-- 2) Two foods that are favorites of children are pizza and hamburgers. Which of these things do children write about more often? Which do they have the most to say about when they do? a. Return the total number of poems that mention pizza and total number that mention the word hamburger in the TEXT or TITLE, also return the average character count for poems that mention pizza and also for poems that mention the word hamburger in the TEXT or TITLE. Do this in a single query, (i.e. your output should contain all the information).

SELECT 
	COUNT (CASE WHEN text ILIKE '%Pizza%' OR title  ILIKE '%Pizza%' THEN id END) AS 			pizza_count,
	COUNT(CASE WHEN text ILIKE '%Hamburger%' OR title  ILIKE '%Hamburger%' THEN id END) AS 		burger_count,
	ROUND(AVG(CASE WHEN text ILIKE '%Pizza%' OR title ILIKE '%Pizza%' THEN char_count 			END), 2) AS pizza_char_avg,
	ROUND(AVG(CASE WHEN text ILIKE '%Hamburger%' OR title  ILIKE '%Hamburger%' THEN 			char_count END), 2) AS burger_char_avg
FROM poem;

-- 		Children write substantially more poems about pizza than hamburgers. They have 			slightly more to say about hamburgers, though.


-- 3) Do longer poems have more emotional intensity compared to shorter poems?
-- a. Start by writing a query to return each emotion in the database with its average intensity and average character count.
SELECT e.name AS emotion,
	ROUND(AVG(intensity_percent), 2) AS avg_intensity,
	ROUND(AVG(char_count), 2) AS avg_char_count
FROM poem_emotion AS pe
JOIN emotion AS e
ON pe.emotion_id = e.id
JOIN poem AS p
ON p.id = pe.poem_id
GROUP BY e.name;

-- Which emotion is associated the longest poems on average?
SELECT e.name AS emotion,
	ROUND(AVG(intensity_percent), 2) AS avg_intensity,
	ROUND(AVG(char_count), 2) AS avg_char_count
FROM poem_emotion AS pe
JOIN emotion AS e
ON pe.emotion_id = e.id
JOIN poem AS p
ON p.id = pe.poem_id
GROUP BY e.name
ORDER BY avg_char_count DESC
LIMIT 1;

--		Anger has the longest average character count: 261.16.

-- Which emotion has the shortest?
SELECT e.name AS emotion,
	ROUND(AVG(intensity_percent), 2) AS avg_intensity,
	ROUND(AVG(char_count), 2) AS avg_char_count
FROM poem_emotion AS pe
JOIN emotion AS e
ON pe.emotion_id = e.id
JOIN poem AS p
ON p.id = pe.poem_id
GROUP BY e.name
ORDER BY avg_char_count ASC
LIMIT 1;

--		Joy has the shortest average character count: 220.99.

-- b. Convert the query you wrote in part a into a CTE. Then find the 5 most intense poems that express anger and whether they are to be longer or shorter than the average angry poem.
WITH emotion_cte AS (
	SELECT e.name,
		ROUND(AVG(intensity_percent), 2) AS avg_intensity,
		ROUND(AVG(char_count), 2) AS avg_char_count
	FROM poem_emotion AS pe
	JOIN emotion AS e
	ON pe.emotion_id = e.id
	JOIN poem AS p
	ON p.id = pe.poem_id
	GROUP BY e.name)
SELECT title, 
	e2.name AS emotion,
	text,
	intensity_percent,
	char_count,
	CASE
		WHEN char_count > emotion_cte.avg_char_count THEN 'longer'
		WHEN char_count < emotion_cte.avg_char_count THEN 'shorter'
		END AS length_vs_avg
FROM poem AS p2
JOIN poem_emotion AS pe2
ON p2.id = pe2.poem_id
JOIN emotion AS e2
ON pe2.emotion_id = e2.id
JOIN emotion_cte
ON emotion_cte.name = e2.name
WHERE emotion_cte.name = 'Anger'
ORDER BY intensity_percent DESC
LIMIT 5;

-- What is the most angry poem about?

-- 		There are two that match intensity. The first one is a child's feelings about 			summer, using terms like "wicked", "outraged with heat", and "perfect" to describe 		it. 

-- 		The second poem is a limmerick about a horse who did an irish jig with ants down 		its pants. 

-- Do you think these are all classified correctly?

-- 		There is reason to doubt that these poems are all classified correctly. Although 		the top poems used intense words like "wicked" and "outraged", the words, when 			used in the poems, seem to take on a more pleasant context. 

-- Compare the 5 most joyful poems by 1st graders to the 5 most joyful poems by 5th graders.

(SELECT grade_id AS grade, title, text, e.name AS emotion, intensity_percent
FROM poem_emotion AS pe
JOIN emotion AS e
ON pe.emotion_id = e.id
JOIN poem AS p
ON p.id = pe.poem_id
JOIN author AS a
ON p.author_id = a.id
WHERE e.name = 'Joy'
	AND grade_id = 1
ORDER BY intensity_percent DESC
LIMIT 5)
UNION ALL
(SELECT grade_id AS grade, title, text, e.name AS emotion, intensity_percent
FROM poem_emotion AS pe
JOIN emotion AS e
ON pe.emotion_id = e.id
JOIN poem AS p
ON p.id = pe.poem_id
JOIN author AS a
ON p.author_id = a.id
WHERE e.name = 'Joy'
	AND grade_id = 5
ORDER BY intensity_percent DESC
LIMIT 5);

-- -- Top 5 joyful poems for 1st graders:
-- 		-"Waterfall"
-- 		-"When it Rains"
-- 		-"Kites"
-- 		-"The Book"
-- 		-"A Kid in a Box"

-- -- Top 5 joyful poems for 5th graders:
-- 		-"My Dog"
-- 		-"Lightning"
-- 		-"Dark"
-- 		-"The Double Play"
-- 		-"Paperclip Road"
	
-- a. Which group writes the most joyful poems according to the intensity score?
WITH cte AS (
(SELECT grade_id, title, text, e.name, intensity_percent
FROM poem_emotion AS pe
JOIN emotion AS e
ON pe.emotion_id = e.id
JOIN poem AS p
ON p.id = pe.poem_id
JOIN author AS a
ON p.author_id = a.id
WHERE e.name = 'Joy'
	AND grade_id = 1
ORDER BY intensity_percent DESC
LIMIT 5)
UNION ALL
(SELECT grade_id, title, text, e.name, intensity_percent
FROM poem_emotion AS pe
JOIN emotion AS e
ON pe.emotion_id = e.id
JOIN poem AS p
ON p.id = pe.poem_id
JOIN author AS a
ON p.author_id = a.id
WHERE e.name = 'Joy'
	AND grade_id = 5
ORDER BY intensity_percent DESC
LIMIT 5))
SELECT ROUND(AVG(CASE WHEN grade_id = 1 THEN intensity_percent END), 2) AS firstgrade_avg,
	ROUND(AVG(CASE WHEN grade_id = 5 THEN intensity_percent END), 2) AS fifthgrade_avg
FROM cte;

--		5th graders write more joyful poems according to the intensity score category.

-- b. How many times do males show up in the top 5 poems for each grade? Females?
WITH cte AS (
(SELECT grade_id, title, text, e.name, intensity_percent, gender_id
FROM poem_emotion AS pe
JOIN emotion AS e
ON pe.emotion_id = e.id
JOIN poem AS p
ON p.id = pe.poem_id
JOIN author AS a
ON p.author_id = a.id
WHERE e.name = 'Joy'
	AND grade_id = 1
ORDER BY intensity_percent DESC
LIMIT 5)
UNION ALL
(SELECT grade_id, title, text, e.name, intensity_percent, gender_id
FROM poem_emotion AS pe
JOIN emotion AS e
ON pe.emotion_id = e.id
JOIN poem AS p
ON p.id = pe.poem_id
JOIN author AS a
ON p.author_id = a.id
WHERE e.name = 'Joy'
	AND grade_id = 5
ORDER BY intensity_percent DESC
LIMIT 5))
SELECT grade_id AS grade_number, 
	COUNT (CASE WHEN gender_id = 1 THEN title END) AS female_count,
	COUNT (CASE WHEN gender_id = 2 THEN title END) AS male_count
FROM cte
WHERE gender_id IN (1, 2)
GROUP BY grade_id;

--		Males appear twice in 1st grade, and 4 times in 5th grade. Females appear once in 		each grade.

-- 5) Robert Frost was a famous American poet. There is 1 poet named robert per grade.
-- a. Examine the 5 poets in the database with the name robert. Create a report showing the distribution of emotions that characterize their work by grade.
SELECT DISTINCT p.id, 
	author_id, 
	grade_id, 
	emotion_id, 
	e.name,
	intensity_percent
FROM poem AS p
INNER JOIN author AS a
ON p.author_id = a.id
INNER JOIN poem_emotion AS pe
ON pe.poem_id = p.id
JOIN emotion AS e
ON pe.emotion_id = e.id
WHERE a.name ILIKE 'Robert';

-- b. Export this report to Excel and create an appropriate visualization that shows what you have found. 

-- 		See excel workbook titled "Poetry_Emotion_visualization"

-- c. Write a short description that summarizes the visualization.

-- This graph shows the distribution of emotional id's collected through poems written by students of grade levels 1 through 5 by children named "Robert". As the grade levels progress, the volume of poems increase for us to sample from, and the variety of emotions expressed grows more complex. The Roberts in fourth and fith grade tend to write more poems that express sadness than any other emotion. Interestingly, of the two poems written by Robert from first grade, one also expresses sadness, while the other expresses fear. It might be natural to conclude that as children develop, their emotional capacity grows, and more instances might arise for them to express any sadness they may be feeling through their own poetry.