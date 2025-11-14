clc; clear; close all;
%% Snimanje baze
disp('Snimak trening baze podataka');
training_set = record_database(3, 10, 16000);

%% Vremenski oblik cifara
fs = 16000;
Ts = 1/fs;
cifra1 = training_set{1, 1};
cifra2 = training_set{2, 1};
cifra3 = training_set{3, 1};

cifra1_p = preprocessing(cifra1, fs);
cifra2_p = preprocessing(cifra2, fs);
cifra3_p = preprocessing(cifra3, fs);

t1 = 0:1/fs:(length(cifra1_p)-1)/fs;
t2 = 0:1/fs:(length(cifra2_p)-1)/fs;
t3 = 0:1/fs:(length(cifra3_p)-1)/fs;

figure()
plot(t1, cifra1_p);
xlabel('t[s]'); ylabel('y[t]');
title('Dva');

figure()
plot(t2, cifra2_p);
xlabel('t[s]'); ylabel('y[t]');
title('Tri');

figure()
plot(t3, cifra3_p);
xlabel('t[s]'); ylabel('y[t]');
title('Cetiri');

%% Ilustracija LPC i kepstralnih koeficijenata
win = round(20e-3 * fs);
p = 14;

num = round(length(cifra1_p)/win);
LPCs_ugr = zeros(p+1,num); 
k=1;
for i=1:win:(length(cifra1_p)-win)
    LPCs_ugr(:,k) = aryule(cifra1_p(i:(i+win-1)),p);
    k = k+1;
end
cepstral_features = mfcc(cifra1_p, fs, 'NumCoeffs', 12);

figure()
plot(LPCs_ugr)
title('LPC za cifru 2')

figure()
plot(cepstral_features)
title('Kepstralni koeficijenti za cifru 2')


num = round(length(cifra2_p)/win);
LPCs_ugr = zeros(p+1,num); 
k=1;
for i=1:win:(length(cifra2_p)-win)
    LPCs_ugr(:,k) = aryule(cifra2_p(i:(i+win-1)),p);
    k = k+1;
end
cepstral_features = mfcc(cifra2_p, fs, 'NumCoeffs', 12);

figure()
plot(LPCs_ugr)
title('LPC za cifru 3')

figure()
plot(cepstral_features)
title('Kepstralni koeficijenti za cifru 3')


num = round(length(cifra3_p)/win);
LPCs_ugr = zeros(p+1,num); 
k=1;
for i=1:win:(length(cifra3_p)-win)
    LPCs_ugr(:,k) = aryule(cifra3_p(i:(i+win-1)),p);
    k = k+1;
end
cepstral_features = mfcc(cifra3_p, fs, 'NumCoeffs', 12);

figure()
plot(LPCs_ugr)
title('LPC za cifru 4')

figure()
plot(cepstral_features)
title('Kepstralni koeficijenti za cifru 4')

%% Klasifikacija

[train_features, train_labels] = extract_features(training_set, 16000);
train_features_normalized = (train_features - mean(train_features)) ./ std(train_features);   

Mdl = fitcecoc(train_features_normalized, train_labels);

train_predicted_labels = predict(Mdl, train_features_normalized);  
train_confusion_matrix = confusionmat(train_labels, train_predicted_labels); 

figure();
heatmap(train_confusion_matrix, 'Title', 'Konfuziona matrica za trening set');
colorbar;
%% Testiranje
test_classification(Mdl, 16000, train_features); 