function Tp = estimator(x, lambda, tau, win, fs)
indx = find(x,1); 
pocetak = indx + tau;
kraj = 0;
A = x(indx);

for i = pocetak:win
    if (x(i)>=A*exp(-lambda.*(i-pocetak)))
        kraj = i;
        break
    end
end

if kraj == 0
    Tp = win/fs;
else
    
Tp = (kraj-indx)/fs;
end
end