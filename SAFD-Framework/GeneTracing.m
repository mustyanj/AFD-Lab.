function GeneIndex = GeneTracing(An, LenSig)
Time = linspace(0, 2*pi, LenSig);
NumAn = length(An);
figure;
labels = [];
for i = 1:NumAn
    an = An{i};
    phas = angle(an);
    Phase = phas;
    phas(Phase<0) = phas(Phase<0)+2*pi;
    for j = 1:length(an)
        phase = phas(j);
        diffphase = abs(phase - Time);
        [~, index(j)] = min(diffphase);
    end
    UniqAn = unique(index, 'stable');
    GeneIndex{i} = UniqAn;
    Label = ['Class ', num2str(i)];
    labels = [labels; Label];
    plot(1:length(UniqAn), UniqAn,'o','LineWidth',3);
    hold on;
    xlabel('Gene number');
    ylabel('Gene serial number');
end
    legend(labels);
end