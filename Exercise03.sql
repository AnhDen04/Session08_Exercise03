CREATE TABLE employees
(
    emp_id    SERIAL PRIMARY KEY,
    emp_name  VARCHAR(100),
    job_level INT,
    salary    NUMERIC
);

INSERT INTO employees (emp_name, job_level, salary)
VALUES ('Nguyễn Văn A', 1, 10000000),
       ('Trần Thị B', 2, 15000000),
       ('Lê Văn C', 3, 20000000),
       ('Phạm Thị D', 4, 12000000);

--Tạo Procedure
CREATE OR REPLACE PROCEDURE adjust_salary(
    IN p_emp_id INT,
    OUT p_new_salary NUMERIC
)
    LANGUAGE plpgsql
AS $$
DECLARE
    -- Khai báo các biến cục bộ để hứng dữ liệu từ bảng
    v_current_salary NUMERIC;
    v_job_level INT;
BEGIN
    -- 1. Lấy mức lương hiện tại và job_level của nhân viên gán vào biến
    SELECT salary, job_level INTO v_current_salary, v_job_level
    FROM employees
    WHERE emp_id = p_emp_id;

    -- Kiểm tra nếu nhân viên không tồn tại để tránh lỗi
    IF v_current_salary IS NULL THEN
        RAISE EXCEPTION 'Lỗi: Không tìm thấy nhân viên có ID là %', p_emp_id;
    END IF;

    -- 2. Tính toán mức lương mới
    IF v_job_level = 1 THEN
        p_new_salary := v_current_salary * 1.05; -- Tăng 5%
    ELSIF v_job_level = 2 THEN
        p_new_salary := v_current_salary * 1.10; -- Tăng 10%
    ELSIF v_job_level = 3 THEN
        p_new_salary := v_current_salary * 1.15; -- Tăng 15%
    ELSE
        -- Nếu job_level không thuộc 1, 2, 3 thì giữ nguyên mức lương cũ
        p_new_salary := v_current_salary;
    END IF;

    -- 3. UPDATE để lưu mức lương mới vào cơ sở dữ liệu
    UPDATE employees
    SET salary = p_new_salary
    WHERE emp_id = p_emp_id;

END;
$$;

DO $$
DECLARE
p_new_salary NUMERIC;
BEGIN
    CALL adjust_salary(3,p_new_salary);

    RAISE NOTICE 'Cập nhật thành công! Mức lương mới của nhân viên là: %', p_new_salary;
end;
$$;
