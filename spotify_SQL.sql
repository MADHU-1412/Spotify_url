create database spotify_database;

use spotify_database;
CREATE TABLE IF NOT EXISTS spotify_tracks (
    id INT AUTO_INCREMENT PRIMARY KEY,
    track_name VARCHAR(255),
    artist VARCHAR(255),
    album VARCHAR(255),
    popularity INT,
    duration_minutes FLOAT
)


select * from spotify_tracks;


SELECT track_name, artist, album, popularity
FROM spotify_tracks
ORDER BY popularity DESC
LIMIT 1;


SELECT AVG(popularity) AS average_popularity
FROM spotify_tracks;


SELECT track_name, artist, duration_minutes
FROM spotify_tracks
WHERE duration_minutes > 4.0;

SELECT 
    CASE 
        WHEN popularity >= 80 THEN 'Very Popular'
        WHEN popularity >= 50 THEN 'Popular'
        ELSE 'Less Popular'
    END AS popularity_range,
    COUNT(*) AS track_count
FROM spotify_tracks
GROUP BY popularity_range;

SELECT
  COUNT(*) AS total_tracks,
  COUNT(DISTINCT artist) AS distinct_artists,
  STDDEV_POP(popularity) AS stddev_popularity,
  MIN(popularity) AS min_popularity,
  MAX(popularity) AS max_popularity,
  AVG(duration_minutes) AS avg_duration_min
FROM spotify_tracks;

-- rank tracks per artist and global popularity rank
SELECT
  id,
  track_name,
  artist,
  popularity,
  ROW_NUMBER() OVER (PARTITION BY artist ORDER BY popularity DESC) AS rank_per_artist,
  RANK() OVER (ORDER BY popularity DESC) AS global_rank,
  PERCENT_RANK() OVER (ORDER BY popularity DESC) AS popularity_percentile
FROM spotify_tracks;

-- Top-N per group (top 2 tracks per artist)
WITH ranked AS (
  SELECT *,
    ROW_NUMBER() OVER (PARTITION BY artist ORDER BY popularity DESC) AS rn
  FROM spotify_tracks
)
SELECT id, artist, track_name, popularity
FROM ranked
WHERE rn <= 2
ORDER BY artist, popularity DESC;

-- Compare each track to the artist average
SELECT
  id, track_name, artist, popularity,
  AVG(popularity) OVER (PARTITION BY artist) AS artist_avg_popularity,
  popularity - AVG(popularity) OVER (PARTITION BY artist) AS diff_from_artist_avg
FROM spotify_tracks;

-- Conditional aggregation
SELECT
  artist,
  COUNT(*) AS total_tracks,
  SUM(popularity >= 80) AS very_popular_count,
  SUM(duration_minutes > 4.0) AS long_tracks_count,
  SUM(popularity >= 80 AND duration_minutes > 4.0) AS very_popular_and_long
FROM spotify_tracks
GROUP BY artist
ORDER BY total_tracks DESC;

-- tracks that beat their album average
WITH album_avg AS (
  SELECT album, AVG(popularity) AS album_avg_pop
  FROM spotify_tracks
  GROUP BY album
)
SELECT s.id, s.track_name, s.album, s.popularity, a.album_avg_pop
FROM spotify_tracks s
JOIN album_avg a USING (album)
WHERE s.popularity > a.album_avg_pop
ORDER BY s.popularity DESC;
