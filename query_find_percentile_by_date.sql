-- [[함수]] DB에서 파일 크기가 P(t_pval)에 가장 가까운 1개를 t_end_date 이전까지에서 가져옴
WITH vars AS (
    SELECT
        'test' AS t_title, -- 문서 제목
        '1234' AS t_code,  -- 문서 코드
        0.5    AS t_pval,  -- p(n) 값에 들어갈 퍼센티지
        DATE '2026-04-23' AS t_end_date -- 이 날짜 미포함
)
SELECT d.* FROM db d, vars v  -- db의 별칭은 d, vars의 별칭은 v
WHERE d.title = v.t_title
  AND d.code  = v.t_code
  -- t_id 앞 8자리(YYYYMMDD)를 날짜로 변환하여 비교
  AND TO_DATE(SUBSTRING(d.t_id FROM 1 FOR 8), 'YYYYMMDD') < v.t_end_date -- 20260423 미포함 = 20260422까지 포함
-- p(n) 백분위 값과 차를 구한 후 차이가 적은 순으로 정렬
ORDER BY ABS(
    d.size - (
        SELECT PERCENTILE_CONT((SELECT t_pval FROM vars)) WITHIN GROUP (ORDER BY d.size)
        FROM db d, vars v
        WHERE d.title = v.t_title
          AND d.code  = v.t_code
          -- 서브쿼리에도 동일하게 t_id 기반 날짜 조건 적용
          AND TO_DATE(SUBSTRING(d.t_id FROM 1 FOR 8), 'YYYYMMDD') < v.t_end_date
    )
)
-- 첫 1개만을 가져 오면서 중앙값에 해당하는 문서를 가져 옴
LIMIT 1;
