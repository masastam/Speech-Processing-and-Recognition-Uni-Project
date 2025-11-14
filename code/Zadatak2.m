clc; clear; close all;

%% Snimanje sekvence

fs = 8000;
Ts = 1/fs;

nchans = 1;
nbits = 16;
duration = 20;

N = duration*fs;

x = audiorecorder(fs, nbits, nchans);
disp('Pocetak snimanja');
recordblocking(x, duration);
disp('Kraj snimanja');

y = getaudiodata(x);

audiowrite("sekvenca3.wav", y, fs);
[x, Fs] = audioread('sekvenca3.wav');

figure()
plot(0:Ts:(length(x)-1)*Ts, x);
xlabel('t [s]');
ylabel('y(t)');
title('Prikaz govorne sekvence u vremenu')

%% mi kvantizator
Xmax = max(abs(x));
figure('Position', [100, 100, 1000, 800]);
legend_entries = [];
colors = lines(6);
color_index = 1;

mi = 100;
for b = [4, 8, 12]
    aten = 0.1:0.01:1;
    M = 2^b; 
    d = 2*Xmax/M;
    clear SNR xvar;
    SNR1 = [];
    SNR = [];
    xvar1 = [];
    for i=1:length(aten)
        x1 = aten(i)*x;
        x1q_uni = round(x1/d)*d;
        x1q_uni(x1>(M-1)*d/2)=(M/2-1)*d;
        x1q_uni(x1<-(M-1)*d/2) = -(M/2-1)*d;
        SNR = [SNR, 10*log10(var(x1)/var(x1-x1q_uni))];
        
        xvar1 = [xvar1 var(x1)];
        x_comp = Xmax*log10(1+mi*abs(x1)/Xmax)/(log10(1+mi)).*(sign(x1));
        xq_mi = round(x_comp/d)*d;
        x_mi_decomp =1/mi*sign(xq_mi).*((1+mi).^(abs(xq_mi)/Xmax)-1)*Xmax;
        SNR1 = [SNR1 10*log10(var(x1)/var(x1-x_mi_decomp))];
    end

    hold on;

    semilogx(Xmax./(sqrt(xvar1)),SNR1,'Color', colors(color_index, :), 'LineStyle', '-');
    semilogx(Xmax./(sqrt(xvar1)),4.77+6*b-20*log10(log(1+mi))-10*log10(1+(Xmax./mi)^2./xvar1+sqrt(2)*Xmax./mi./sqrt(xvar1)),'Color', colors(color_index, :), 'LineStyle', '-.');
    
    legend_entries = [legend_entries, {sprintf('Eksperimentalno (B=%d)', b)}];
    legend_entries = [legend_entries, {sprintf('Teoretski (B=%d)', b)}]; 
    color_index = color_index + 1;
end
legend(legend_entries, 'Location', 'eastoutside');
title('Karakteristike kompanding kvantizatora za mi=100')

figure('Position', [100, 100, 1000, 800]);
legend_entries = [];
colors = lines(6);
color_index = 1;
mi = 500;
for b = [4, 8, 12]
    aten = 0.1:0.01:1;
    M = 2^b; 
    d = 2*Xmax/M;
    clear SNR xvar;
    SNR1 = [];
    SNR = [];
    xvar1 = [];
    for i=1:length(aten)
        x1 = aten(i)*x;
        x1q_uni = round(x1/d)*d;
        x1q_uni(x1>(M-1)*d/2)=(M/2-1)*d;
        x1q_uni(x1<-(M-1)*d/2) = -(M/2-1)*d;
        SNR = [SNR, 10*log10(var(x1)/var(x1-x1q_uni))];
        
        xvar1 = [xvar1 var(x1)];
        x_comp = Xmax*log10(1+mi*abs(x1)/Xmax)/(log10(1+mi)).*(sign(x1));
        xq_mi = round(x_comp/d)*d;
        x_mi_decomp =1/mi*sign(xq_mi).*((1+mi).^(abs(xq_mi)/Xmax)-1)*Xmax;
        SNR1 = [SNR1 10*log10(var(x1)/var(x1-x_mi_decomp))];
    end

    hold on;

    semilogx(Xmax./(sqrt(xvar1)),SNR1,'Color', colors(color_index, :), 'LineStyle', '-');
    semilogx(Xmax./(sqrt(xvar1)),4.77+6*b-20*log10(log(1+mi))-10*log10(1+(Xmax./mi)^2./xvar1+sqrt(2)*Xmax./mi./sqrt(xvar1)),'Color', colors(color_index, :), 'LineStyle', '-.');
    
    legend_entries = [legend_entries, {sprintf('Eksperimentalno (B=%d)', b)}];
    legend_entries = [legend_entries, {sprintf('Teoretski (B=%d)', b)}]; 
    color_index = color_index + 1;
end
legend(legend_entries, 'Location', 'eastoutside');
title('Karakteristike kompanding kvantizatora za mi=500')

%% Delta kvantizator
[x, Fs] = audioread('sekvenca3.wav');
Q = 0.06;
xmean = mean(x);
L = length(x);
i1 = 6.2*Fs;
i2 = 6.3*Fs;

d = zeros(1,L);
d(1) = 1;
c = zeros(1,L);
dd = zeros(1,L);
dd(1) = Q;
xx = zeros(1,L);
xx(1) = xmean + dd(1);

for i = 2:L
    d(i) = x(i) - xx(i-1);
    if (d(i) > 0)
        c(i) = 0;
        dd(i) = Q;
    else
        c(i) = 1;
        dd(i) = -Q;
    end
    xx(i) = xx(i-1) + dd(i);
end
figure();
t = 0:1/fs:(20-1/fs);
plot(t(i1:i2), x(i1:i2), 'b-', t(i1:i2), x(i1:i2), 'g*', t(i1:i2), xx(i1:i2), 'kx');
legend('Originalni signal','Semplovani signal','Kvantizovani signal');
title('Optimalno podesen delta kvantizator')