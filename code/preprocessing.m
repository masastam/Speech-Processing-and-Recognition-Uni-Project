function [processed_signal] = preprocessing(signal, fs)
    [b, a] = butter(6, [100 3500] / (fs / 2), 'bandpass');
    yf = filter(b, a, signal);
    wl = fs*20*1e-3; 
    E = zeros(1,length(yf));
    
    for i = wl:length(yf)-1
        rng = i-wl+1:i;
        E(i) = sum(yf(rng).^2);
    end
    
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
    processed_signal = yf(pocetak(1):kraj(1));
end

