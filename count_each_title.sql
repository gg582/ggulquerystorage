-- [[함수]] DB에서 문서 코드가 t_code, 날짜가 2026년 4월 23일보다 빠른 것을 제목별로 count를 세아림
WITH vars AS (
    SELECT
        '1234' AS t_code,                  -- 문서 코드
        date '2026-04-23' as t_end_date    -- 끝 날짜
)
-- 제목별로 그룹화하여 count 집계 함수를 이용해서 항목의 수를 세아림
SELECT d.title, count(d.*) AS count       -- 제목, count 2개의 column 리턴
FROM db d, vars v                          -- db의 별칭은 d, vars의 별칭은 v
WHERE  d.code  = v.t_code
  -- t_id 앞 8자리(YYYYMMDD)를 날짜로 변환하여 비교
  AND TO_DATE(
      SUBSTRING(d.t_id FROM 1 FOR 8), -- 원본 입력: 20260423aDfje
      'YYYYMMDD'
  ) < v.t_end_date -- 20260423 미포함 = 20260422까지 포함
GROUP BY d.title;                          -- 제목별로 그룹화
