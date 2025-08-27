clear
close all
clc
%%
pathd = 'N:\Projects\Prion project\For analysis\dataframe_new\repetition';
pathc = 'C:\Users\katja\SISSA\Reinhard Lab - Documents\LabCode\Lab_Helpers';
addpath(genpath(pathc))
%%
%stimulus start is at 1800
%stimulus end is at 1960
list = dir(fullfile(pathd,'*.csv'));
KO = [1 2 4 5 8];

figure
kocount =  0;
ALLKO = zeros(length(KO),20,721); KOESCAPE = zeros(length(KO),20);
for l = 1:length(list)
    T = readtable(fullfile(pathd,list(l).name));

    subplot(2,4,l)
    collData = []; firstEscape = [];
    for r = 1:size(T,1)
        X = table2array(T(r,1)); X = str2num(X{1});
        Y = table2array(T(r,2)); Y = str2num(Y{1});
        S = table2array(T(r,7)); S = str2num(S{1});
        escp = table2array(T(r,10)); escp = str2num(escp{1});
        collData = [collData;S(1680:2400)];
        tmp = find(S(1850:2400)>30);
        if ~isempty(tmp)
            firstEscape = [firstEscape;tmp(1)+1850-1680];
        else
            firstEscape = [firstEscape;0];
        end
    end
    imagesc(collData,[0 80])
    colmapnew = cmocean('balance',120,'pivot',30);
    set(gca,'colormap',colmapnew)
    hold on
    plot([120 120],[0.5 size(collData,1)+0.5],'-k')
    for x = 1:length(firstEscape)
        if firstEscape(x)>0
            plot([firstEscape(x) firstEscape(x)],[x-0.5 x+0.5],'-k','linewidth',3)
        end
    end

    if ~isempty(find(KO==l))
        kocount = kocount + 1;
        ALLKO(kocount,1:size(collData,1),:) = collData;
        KOESCAPE(kocount,1:size(collData,1)) = firstEscape;
    end

end
%%
figure
subplot(2,2,1)
coll = [];
for r = 1:20
    curr = find(KOESCAPE(:,r)>0);
    all = find(ALLKO(:,r,1)>0);
    perc = 100/length(all)*length(curr);
    plot(r,perc,'ok')
    hold on
    coll = [coll perc];
end
plot(coll,'-k')
axis([0 21 0 110])
ylabel('percent escaping')
xlabel('repetition')

subplot(2,2,2)
colmapnew = cmocean('thermal',length(KO)+2);
for a = 1:size(ALLKO,1)
    lats = KOESCAPE(a,:);
    first = find(lats>0);
    lperc = 100./lats(first(1)).*lats;
    % plot(find(lperc>0),lperc(lperc>0),'o','color',colmapnew(a,:))
    hold on
    plot(find(lperc>0),lperc(lperc>0),'-','color',colmapnew(a,:))
end
plot([0 21],[100 100],'-k')
xlabel('repetition')
ylabel('latency in % from first escape')
axis([0 21 0 220])

subplot(2,2,3)
colmapnew = cmocean('thermal',length(KO)+2);
for a = 1:size(ALLKO,1)
    lats = KOESCAPE(a,:);
    spd = [];
    for l = 1:length(lats)
        if lats(l)>0
            if lats(l)<size(ALLKO,3)-60
            mx = max(ALLKO(a,l,lats(l):lats(l)+60));
            else
mx = max(ALLKO(a,l,lats(l):end));
            end
            spd = [spd mx];
        else
            spd = [spd 0];
        end
    end
    first = find(lats>0);
    lperc = 100./spd(first(1)).*spd;
    % plot(find(lperc>0),lperc(lperc>0),'o','color',colmapnew(a,:))
    hold on
    plot(find(lperc>0),lperc(lperc>0),'-','color',colmapnew(a,:))
end
plot([0 21],[100 100],'-k')
xlabel('repetition')
ylabel('escape speed in % from first escape')
axis([0 21 0 250])


