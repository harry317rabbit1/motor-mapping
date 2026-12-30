function processed_data = process_data(data)
    % 将矩阵中负数转为0，整数1和0保持不变
    data(data < 0) = 0;

    % 保持原矩阵中的数据
    original_data = data;

    % 将矩阵中的整数1和0变为NaN，以便后续排序时忽略它们
    data(data == 0 | data == 1) = NaN;

    % 获取矩阵中的所有非NaN元素
    non_zero_elements = data(~isnan(data));

    % 如果非NaN元素不足5个，则将这些非NaN元素全改为5
    if length(non_zero_elements) < 5
        data = original_data;
        data(ismember(data, non_zero_elements)) = 5;
    else
        % 找出非0元素中最大的20个数
        [~, sorted_indices] = sort(non_zero_elements, 'descend');
        top_20_indices = sorted_indices(1:min(20, length(sorted_indices)));
        top_20_values = non_zero_elements(top_20_indices);

        % 恢复原矩阵中整数1和0的位置
        data = original_data;

        % 对前20个数进行分级
        if length(top_20_values) >= 5
            max_5 = top_20_values(1:5);
            data(ismember(data, max_5)) = 5;
        end
        if length(top_20_values) >= 10
            second_5 = top_20_values(6:10);
            data(ismember(data, second_5)) = 4;
        end
        if length(top_20_values) >= 15
            third_5 = top_20_values(11:15);
            data(ismember(data, third_5)) = 3;
        end
        if length(top_20_values) >= 20
            fourth_5 = top_20_values(16:20);
            data(ismember(data, fourth_5)) = 2;
        end

        % 除前20个数外其他非0数都改为1
        remaining_values = setdiff(non_zero_elements, top_20_values);
        data(ismember(data, remaining_values)) = 1;
    end

    processed_data = data;
end
