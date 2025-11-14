function [pt1,pt2,pt3,pt4,pt5,pt6,pt] = procena_periode(fs,N,m1,m2,m3,m4,m5,m6)

win = round(fs*15e-3);
NN = floor(N/(win/2));
lambda = 120/fs;
tau = round(fs*4e-3);

pt1 = zeros(1, NN); pt2 = zeros(1, NN); pt3 = zeros(1, NN);
pt4 = zeros(1, NN); pt5 = zeros(1, NN); pt6 = zeros(1, NN);

pt = zeros(1, NN);
pt(1) = 200;
k = 2;
for k_win = 1:win/2:N-win+1
    
% prvi estimator
x = m1(k_win:k_win+win-1);
[pt1(k)] = estimator(x, lambda, tau, win, fs);

% drugi estimator
x = m2(k_win:k_win+win-1);
[pt2(k)] = estimator(x, lambda, tau, win, fs);

% treci estimator
x = m3(k_win:k_win+win-1);
[pt3(k)] = estimator(x, lambda, tau, win, fs);

% cetvrti estimator
x = m4(k_win:k_win+win-1);
[pt4(k)] = estimator(x, lambda, tau, win, fs);

% peti estimator
x = m5(k_win:k_win+win-1);
[pt5(k)] = estimator(x, lambda, tau, win, fs);

% sesti estimator
x = m6(k_win:k_win+win-1);
[pt6(k)] = estimator(x, lambda, tau, win, fs);

pt(k) = nanmedian([pt1(k) pt2(k) pt3(k) pt4(k) pt5(k) pt6(k) pt(k-1)]);
k = k + 1;
end