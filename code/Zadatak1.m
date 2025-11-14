clear; close all; clc;
%% Snimanje govorne sekvence
fs = 10000;
Ts = 1/fs;

nchans = 2;
nbits = 16;
duration = 20;

N = duration*fs;

x = audiorecorder(fs, nbits, nchans);
disp('Pocetak snimanja');
recordblocking(x, duration);
disp('Kraj snimanja');

y = getaudiodata(x);

audiowrite("sekvenca1.wav", y, fs);

%% Ucitavanje sekvence i preslusavanje
[y, fs] = audioread("sekvenca1.wav");
sound(y, fs);

%% Prikaz govorne sekvence u vremenu
figure()
plot(0:Ts:(length(y)-1)*Ts, y);
xlabel('t [s]');
ylabel('y(t)');
title('Prikaz govorne sekvence u vremenu')

%% Filtriranje
Nf = 2^13;
Y = fft(y,Nf);
Ya = abs(Y(1:Nf/2));
f = 0:fs/Nf:fs/2-fs/Nf;
figure()
plot(f,Ya);
xlabel('f[Hz]');
ylabel('|Y(jf)|');
title('Amplitudski spektar signala');

wn = [60 3500]/(fs/2);
[b,a] = butter(6,wn,'bandpass');
yf = filter(b,a,y);

figure()
plot(0:Ts:(length(y)-1)*Ts,yf);
xlabel('t[s]');
ylabel('y');
title('Prikaz filtrirane govorne sekvence u vremenu');

Y = fft(yf,Nf);
Ya = abs(Y(1:Nf/2));
f = 0:fs/Nf:fs/2-fs/Nf;
figure()
plot(f,Ya);
xlabel('f[Hz]');
ylabel('|Y(jf)|');
title('Amplitudski spektar filtriranog signala');

%% Racunanje KVE i ZCR

t = 0:Ts:(length(y)-1)*Ts;
wl = fs*20*1e-3; 
E = zeros(1,length(yf));
Z = zeros(1,length(yf));

for i = wl:length(yf)-1
 rng = i-wl+1:i;
 E(i) = sum(yf(rng).^2);
 Z(i) = sum(abs(sign(yf(rng+1))-sign(yf(rng))));
end

Z = Z/2/wl;

figure()
plot(t,yf,t,E); 
title("KVE")
xlabel('t[s]');

figure()
plot(t,yf,t,Z);
title("ZCR")
xlabel('t[s]');

%% Segmentacija na osnovu KVE
ITL = 0.002*max(E);
ITU = 0.2*max(E);
pocetak = []; kraj = [];

for i = 2:length(E)
    if (E(i-1) < ITU && E(i)>ITU)
        pocetak = [pocetak i];
    end
    if(E(i)>ITU && E(i+1)<ITU)
        kraj = [kraj i];
    end
end

reci = zeros(1,length(E));
for i = 1:length(pocetak)
    reci(pocetak(i):kraj(i)) = ones(1,kraj(i)-pocetak(i)+1)*max(E);
end

figure()
plot(t,yf); hold on;
plot(t,reci);
title('Pocetna segmentacija koriscenjem praga ITU')
xlabel('t[s]');
ylabel('y');

for i = 1:length(pocetak)
    while(E(pocetak(i))>ITL)
        pocetak(i) = pocetak(i)-1;
    end
end

for i = 1:length(kraj)
    while(E(kraj(i))>ITL)
        kraj(i) = kraj(i)+1;
    end
end

pocetak = unique(pocetak);
kraj = unique(kraj);
rec = zeros(1,length(yf));
for i = 1:length(pocetak)
    rec(pocetak(i):kraj(i))=max(E)*ones(1,kraj(i)-pocetak(i)+1);
end

figure()
plot(t,yf); hold on;
plot(t,rec);
title('Segmentacija nakon pomeranja granica koriscenjem praga ITL')
xlabel('t[s]');
ylabel('y');

%% Pomeranje granica zasnovana na ZCR
Z_prag = 0.4 * max(Z);
sirina_opsega = 25 * wl;

for i = 1:length(pocetak)
    start = max(1, pocetak(i) - sirina_opsega);
    granica = sum(Z(start:pocetak(i)) > Z_prag);
    
    if granica >= 3
        while Z(pocetak(i)) > Z_prag
            pocetak(i) = pocetak(i) - 1;
        end
    end
end

for i = 1:length(kraj)
    end_sample = min(length(Z), kraj(i) + sirina_opsega);
    granica = sum(Z(kraj(i):end_sample) > Z_prag);
    
    if granica >= 3
        while Z(kraj(i)) > Z_prag
            kraj(i) = kraj(i) + 1;
        end
    end
end

for i = 1:length(pocetak)
    rec(pocetak(i):kraj(i))=max(E)*ones(1,kraj(i)-pocetak(i)+1);
end

figure()
plot(t, yf); hold on;
plot(t, rec);
title('Pomeranje granica zasnovana na ZCR');
xlabel('t[s]');
ylabel('y');

%% Preslusavanje segmentisanih reci
for i = 1:length(pocetak)
    sound(yf(pocetak(i):kraj(i)), fs);
    pause
end

%% Snimanje sekvence za estimaciju pitch periode
fs = 10000;
Ts = 1/fs;

nchans = 2;
nbits = 16;
duration = 12;

N = duration*fs;

x = audiorecorder(fs, nbits, nchans);
disp('Pocetak snimanja');
recordblocking(x, duration);
disp('Kraj snimanja');

y = getaudiodata(x);

audiowrite("sekvenca2.wav", y, fs);

sound(y, fs);

[y, fs] = audioread("sekvenca2.wav");

wn = [60 3500]/(fs/2);
[b,a] = butter(6,wn,'bandpass');
yf = filter(b,a,y);

figure()
plot(0:1/fs:(length(yf)-1)/fs, yf);
xlabel('t [s]');
ylabel('y(t)');
title('Prikaz govorne sekvence u vremenu')

%% Segmentacija reci
t = 0:Ts:(length(y)-1)*Ts;
wl = fs*20*1e-3; 
E = zeros(1,length(yf));
Z = zeros(1,length(yf));

for i = wl:length(yf)-1
 rng = i-wl+1:i;
 E(i) = sum(yf(rng).^2);
 Z(i) = sum(abs(sign(yf(rng+1))-sign(yf(rng))));
end

Z = Z/2/wl;

ITL = 0.002*max(E);
ITU = 0.2*max(E);
pocetak = []; kraj = [];

for i = 2:length(E)
    if (E(i-1) < ITU && E(i)>ITU)
        pocetak = [pocetak i];
    end
    if(E(i)>ITU && E(i+1)<ITU)
        kraj = [kraj i];
    end
end

for i = 1:length(pocetak)
    while(E(pocetak(i))>ITL)
        pocetak(i) = pocetak(i)-1;
    end
end

for i = 1:length(kraj)
    while(E(kraj(i))>ITL)
        kraj(i) = kraj(i)+1;
    end
end

pocetak = unique(pocetak);
kraj = unique(kraj);
rec = zeros(1,length(yf));
for i = 1:length(pocetak)
    rec(pocetak(i):kraj(i))=max(E)*ones(1,kraj(i)-pocetak(i)+1);
end

Z_prag = 0.4 * max(Z);
sirina_opsega = 25 * wl;

for i = 1:length(pocetak)
    start = max(1, pocetak(i) - sirina_opsega);
    granica = sum(Z(start:pocetak(i)) > Z_prag);
    
    if granica >= 3
        while Z(pocetak(i)) > Z_prag
            pocetak(i) = pocetak(i) - 1;
        end
    end
end

for i = 1:length(kraj)
    end_sample = min(length(Z), kraj(i) + sirina_opsega);
    granica = sum(Z(kraj(i):end_sample) > Z_prag);
    
    if granica >= 3
        while Z(kraj(i)) > Z_prag
            kraj(i) = kraj(i) + 1;
        end
    end
end

ys = [];
for i = 1:length(pocetak)
    ys = [ys, yf(pocetak(i):kraj(i))];
end

%% Preslusavanje
sound(ys, fs)
%% Metod paralelnog procesiranja
wn = [100 3500]/(fs/2);
[b,a] = butter(6,wn,'bandpass');
ysf = filter(b,a,ys);

[m1,m2,m3,m4,m5,m6] = formiranje_sekvence(ysf);

n = 1000:1100;
figure();
subplot(7,1,1);
plot(n, ys(n)); title('Ilustracija sekvenci'); xlabel('t(s)');
subplot(7,1,2);
stem(n, m1(n)); title('m1(t)'); xlabel('t(s)');
subplot(7,1,3);
stem(n, m2(n)); title('m2(t)'); xlabel('t(s)');
subplot(7,1,4);
stem(n, m3(n)); title('m3(t)'); xlabel('t(s)');
subplot(7,1,5);
stem(n, m4(n)); title('m4(t)'); xlabel('t(s)');
subplot(7,1,6);
stem(n, m5(n)); title('m5(t)'); xlabel('t(s)');
subplot(7,1,7);
stem(n, m6(n)); title('m6(t)'); xlabel('t(s)');

[pt1,pt2,pt3,pt4,pt5,pt6,pt] = procena_periode(fs,length(ysf),m1,m2,m3,m4,m5,m6);
figure
hold on
plot(1./pt, 'Linewidth', 1.5);
xlabel('Procena pitch frekvencije');

pp = 1/median(pt(2:end));
p_matlab = median(pitch(ys',fs));

disp(['Pitch perioda dobijena rucno: ', num2str(pp), 'Hz']);
disp(['Pitch perioda dobijena iz ugradjene funkcije: ', num2str(p_matlab), 'Hz']);

%% Metod na bazi autokorelacione funkcije

x = ysf;

threshold = 0.0004 * max(x);
x_clip = zeros(1, length(x));
x_clip(x < -threshold) = x(x < -threshold)+threshold;
x_clip(x > threshold) = x(x > threshold)-threshold;
vel = 150;
sum = zeros(1, length(x_clip) - vel);
for k = length(x_clip) - vel
    sum(k) = 0;
end

for k = 1:length(x_clip) - vel
    for i = 1:vel
        sum(k) = sum(k) + x_clip(i)*x_clip(i+k);
    end
    sum(k) = sum(k) / vel;
end
figure()
plot(sum)
title('Autokorelaciona funkcija')
xlabel('n')
ylabel('rx[n]')

[pks, locs] = findpeaks(sum);
[mm, peak1_ind] = min((fs./diff(locs)));
period = locs(peak1_ind+1) - locs(peak1_ind);
pitch_Hz = fs/period;
disp(['Pitch perioda dobijena na osnovu autokorelacione funkcije: ', num2str(pitch_Hz), 'Hz']);