 function [combined_features] = feature_extraction(signal, fs)
    x = signal;
    win = round(20e-3 * fs);  
    num = round(length(x)/win);
    p = 14;
    LPCs_ugr = zeros(p+1,num); 
    k=1;
    
    for i=1:win:(length(x)-win)
        LPCs_ugr(:,k) = aryule(x(i:(i+win-1)),p); 
        k = k+1;
    end
    cepstral_features = mfcc(signal, fs, 'NumCoeffs', 12);
    combined_features = [mean(LPCs_ugr') mean(cepstral_features)];
end