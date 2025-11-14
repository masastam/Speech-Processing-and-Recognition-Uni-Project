function [training_set] = record_database(num_digits, num_repeats, fs)
    training_set = cell(num_digits, num_repeats);
    for digit = 1:num_digits
        for repeat = 1:num_repeats
            disp(['Izgovori cifru: ', num2str(digit+1)]);
            training_set{digit, repeat} = record_sequence(fs);
        end
    end
end