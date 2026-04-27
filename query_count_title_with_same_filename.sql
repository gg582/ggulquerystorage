-- [[함수]] DB에서 특정 제목(t_title)이 포함된 파일명을 찾은 후, 그 파일명 안에서 조건(title = t_title)에 걸리지 않은 모든 title을 반환
WITH vars AS (
    SELECT
        'test' AS t_title                    -- 찾고자 하는 문서 제목
),
matched_filenames AS (
    -- t_title이 포함된 파일명 목록 (중복 제거)
    SELECT DISTINCT d.filename
    FROM db d, vars v                        -- db의 별칭은 d, vars의 별칭은 v
    WHERE d.title = v.t_title
)
SELECT
    d.filename,                              -- 그룹핑 기준이 되는 파일명
    ARRAY_AGG(d.title) AS titles             -- 조건(title = t_title)에 걸리지 않은 title 목록
FROM db d, vars v                            -- db의 별칭은 d, vars의 별칭은 v
WHERE d.filename IN (SELECT filename FROM matched_filenames)
  AND d.title <> v.t_title                   -- t_title에 해당하지 않는 항목만 집계
GROUP BY d.filename;                         -- filename 별로 그룹화
