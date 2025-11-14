function [signal] = record_sequence(fs)
    recorder = audiorecorder(fs, 16, 1);  
    recordblocking(recorder, 2);
    signal = getaudiodata(recorder);
end