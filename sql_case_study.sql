/* QUESTIONS
/* Q1 */
SELECT name FROM Facilities
WHERE membercost > 0;

/* Q2 */
SELECT COUNT(*) AS facilities_no_fee
FROM Facilities
WHERE membercost = 0;

/* Q3 */
SELECT facid, name, membercost, monthlymaintenance
FROM Facilities
WHERE membercost > 0
	AND membercost < 0.2 * monthlymaintenance;

/* Q4 */
SELECT *
FROM Facilities
WHERE facid IN (1, 5);

/* Q5 */
SELECT name, monthlymaintenance,
	CASE WHEN monthlymaintenance > 100 THEN 'expensive'
		ELSE 'cheap'
	END AS '$$'
FROM Facilities;

/* Q6 */
SELECT firstname, surname, joindate
FROM Members
WHERE joindate = (SELECT MAX(joindate) FROM Members);

/* Q7 */
SELECT DISTINCT
	f.name AS court,
	m.firstname || ' ' || m.surname AS member
FROM Bookings AS b
JOIN Facilities AS f on b.facid = f.facid
JOIN Members AS m on b.memid = m.memid
WHERE f.name LIKE 'Tennis%'
ORDER BY member;

/* Q8 */
SELECT
  f.name AS facility,
  m.firstname || ' ' || m.surname AS member,
  CASE
    WHEN b.memid = 0 THEN b.slots * f.guestcost
    ELSE b.slots * f.membercost
  END AS cost
FROM Bookings b
JOIN Facilities f ON b.facid = f.facid
JOIN Members m ON b.memid = m.memid
WHERE b.starttime >= '2012-09-14'
  AND b.starttime <  '2012-09-15'
  AND (
    CASE
      WHEN b.memid = 0 THEN b.slots * f.guestcost
      ELSE b.slots * f.membercost
    END
  ) > 30
ORDER BY cost DESC;

/* Q9 */
SELECT member, facility, cost
FROM (
  SELECT
    m.firstname || ' ' || m.surname AS member,
    f.name AS facility,
    CASE
      WHEN b.memid = 0 THEN b.slots * f.guestcost
      ELSE b.slots * f.membercost
    END AS cost
  FROM Bookings b
  JOIN Members m ON b.memid = m.memid
  JOIN Facilities f ON b.facid = f.facid
  WHERE b.starttime >= '2012-09-14'
    AND b.starttime <  '2012-09-15'
) AS bookings
WHERE cost > 30
ORDER BY cost DESC;

/* PART 2: SQLite
/* Q10 */
SELECT
	f.name,
	SUM(CASE WHEN b.memid = 0 THEN b.slots * f.guestcost
		     ELSE b.slots * f.membercost END) AS revenue
FROM Bookings AS b
LEFT JOIN Facilities AS f
ON b.facid = f.facid
GROUP BY f.facid, f.name
HAVING revenue < 1000
ORDER BY revenue;

/* Q11 */
SELECT
	m.surname || ', ' || m.firstname as member,
	r.surname || ', ' || r.firstname AS recommended_by
FROM Members m
LEFT JOIN Members r ON m.recommendedby = r.memid
ORDER BY m.surname, m.firstname;

/* Q12 */
SELECT
	f.name,
	COUNT(*) AS member_bookings
FROM Bookings AS b
JOIN Facilities AS f on b.facid = f.facid
WHERE b.memid <> 0
GROUP BY f.facid, f.name
ORDER BY member_bookings DESC;

/* Q13 */
SELECT
	strftime('%m/%Y', b.starttime) AS month,
	f.name,
	COUNT(*) AS member_bookings
FROM Bookings AS b
JOIN Facilities AS f
ON b.facid = f.facid
WHERE b.memid <> 0
GROUP BY month, f.facid, f.name
ORDER BY month, f.name;
