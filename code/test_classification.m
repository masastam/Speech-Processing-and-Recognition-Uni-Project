function test_classification(Mdl, fs, train_features)
    confusion_matrix = zeros(3, 3);
    num_test_sequences = 5;
    
    for digit = 1:3
        for i = 1:num_test_sequences
            disp(['Provera za cifru: ', num2str(digit+1), ' provera broj:', num2str(i)]);
            
            test_signal = record_sequence(fs);
            processed_signal = preprocessing(test_signal, fs);
            
            features = feature_extraction(processed_signal, fs);
            features = (features - mean(train_features)) ./ std(train_features); 
            
            predicted_label = predict(Mdl, features);
            disp(predicted_label)
            confusion_matrix(digit, predicted_label-1) = confusion_matrix(digit, predicted_label-1) + 1;
        end
    end
    
   figure();
   heatmap(confusion_matrix, 'Title', 'Konfuziona matrica za test set');
   colorbar;
end
