function [features, labels] = extract_features(training_set, fs)
    num_digits = 3;
    num_repeats = size(training_set, 2);
    features = [];
    labels = [];
    
    for digit = 1:num_digits
        for repeat = 1:num_repeats
            signal = training_set{digit, repeat};
            processed_signal = preprocessing(signal, fs);
            combined_features = feature_extraction(processed_signal, fs);
            features = [features; combined_features];
            l = digit;
            labels = [labels; l];
        end
    end
end