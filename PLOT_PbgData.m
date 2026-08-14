clear
close all
clc
%% === paths ===

% pBase = '/media/NAS1/Data';
% pHelper = '/media/NAS1/Code/Lab_Helpers';
% pData = '/media/NAS1/Data/Neuropixels_singleCells';
pBase = 'N:\Data';
pHelper = 'N:\Code\Lab_Helpers';
pData = 'N:\Data\Neuropixels_singleCells';
pProject = 'N:\Projects\Escape_Polionotus';
pSave = 'N:\Projects\Escape_Polionotus\FENS\PLOT\NPX';

addpath(genpath(pHelper))
load(fullfile(pData,'List_Neuropixels_singleCells'))


SFglx = 30000; %estimated sampling frequency spikeGlx
SFnt = 400; % estimated neurotar sampling frequency

stimulusLookUp = [31	32	33	34	35	315	316	36	37	38	39	310	311	312,...,
    313	314	317	318	319	320	41	42	43	44	45	415	416	46	47	48	49	410,...,
    411	412	413	414	417	418	419	420 421	322	323	324	325	326	327	328	329	330	430];%stimulus IDs
stimulusLookUpNames = {'looming',	'sweeping',	'whiteloom',	'dimm',	'cricket',...,
    'whiteflash',	'chirp'	'DG_T-N',	'DG_TTS-NNI',	'DG_TSS-NII',	'DG_S-I',...,
    'DG_NSS-TII',	'DG_NNS-TTI',	'DG_N-T',	'DG_NNI-TTS',	'DG_NII-TSS',...,
    'sparsenoise',	'DG_I-S',	'DG_TTI-NNS',	'DG_TII-NSS',	'looming_r',...,
    'sweeping_r',	'whiteloom_r',	'dimm_r',	'cricket_r',	'whiteflash_r',...,
    'chirp_r',	'DG_T-N_r',	'DG_TTS-NNI_r',	'DG_TSS-NII_r',	'DG_S-I_r',...,
    'DG_NSS-TII_r',	'DG_NNS-TTI_r',	'DG_N-T_r',	'DG_NNI-TTS_r',	'DG_NII-TSS_r',...,
    'sparsenoise_r',	'DG_I-S_r',	'DG_TTI-NNS_r',	'DG_TII-NSS_r','slowLoom',...,
    "upperLoom",	"bottomLoom",	"verticalSweep",	"upperSweep",...,
    "middleSweep",	"upperWhiteLoom",	"lowerWhiteLoom",	"upperDimming",...,
    "lowerDimming"	'sweeptone'};

warning off
%% extract info
colInfo = {'exp#','date','strain','area (general)','sex','age',...,
    'optogenetics','optogenetics area','chemogenetics','siRNA','neuron specific brain areas','quality','ypos'};

clc
for c = 1:12%length(colInfo)
    now = List_Neuropixels_singleCells(:,c+1);
    if c == 12
        tmp = find(cellfun(@isempty,now));
        now(tmp) = {1};
    end
    if ~ischar(now{1})
        now = cell2mat(now);
    end
    curr = unique(now);
    disp(' ')
    disp(['for column ',int2str(c+1),' "',colInfo{c},'", the following choices are available:'])
    disp(curr)
end
%% add what data to extract
columns2check = [5];%[2]
info2check = {'Pbg'};%{'000072'} to choose all data from experiment 72
% columns2check2 = [12];%quality
% info2check2 = {2};
excludit = '';%excludit = {'20240925b'};

loaddataset = 1;
datasetname = 'dataset_20260610_Pbg.mat';
%% make a list of selected data
if loaddataset == 0
    totake = [];
    for c = 1:length(columns2check)
        if ischar(List_Neuropixels_singleCells{1,columns2check(c)})
            incl = ismember(List_Neuropixels_singleCells(:,columns2check(c)),info2check{c});
            totake = [totake;find(incl)];
        else
            incl = find(cell2mat(List_Neuropixels_singleCells(:,columns2check(c)))==info2check{c});
            totake = [totake;incl];
        end

    end
    totake = unique(totake);
    % temp = [];
    % for c = 1:length(columns2check2)
    %     if ischar(List_Neuropixels_singleCells{1,columns2check2(c)})
    %         incl = ismember(List_Neuropixels_singleCells(:,columns2check2(c)),info2check2{c});
    %         temp = [temp;find(incl)];
    %     else
    %         incl = find(cell2mat(List_Neuropixels_singleCells(:,columns2check2(c)))==info2check2{c});
    %         temp = [temp;incl];
    %     end
    % end
    % totake = intersect(temp,totake);

    excl = find(cellfun(@isempty,List_Neuropixels_singleCells(:,12)));
    totake = setdiff(totake,excl);
end
%% collect Metadata
if loaddataset == 0
    YPOSs = List_Neuropixels_singleCells(totake,14);
    date_exp = strcat(char(List_Neuropixels_singleCells{totake, 2}), '_', char(List_Neuropixels_singleCells{totake, 3}));
    quality = List_Neuropixels_singleCells(totake,13);
    brainarea = List_Neuropixels_singleCells(totake,12);
    genotype = List_Neuropixels_singleCells(totake,4);
    %
    % YPOSs = []; date_exp = []; quality = []; brainarea = cell(length(totake),1);
    % for t = 1:length(totake)
    %     clear META
    %     load(fullfile(pData,List_Neuropixels_singleCells{totake(t),1}),'META')
    %     YPOSs = [YPOSs;META.ypos];
    %     date_exp = [date_exp;[META.exp,'_',META.date]];
    %     quality = [quality;META.quality];
    %     brainarea{t} = META.brainArea;
    % end
    YPOSs2 = flipud(YPOSs);
end
%% find brainarea id
if loaddataset == 0
    brainarea2 = [];
    for b = 1:length(brainarea)
        if ~isempty(regexp(brainarea{b},'PBG'))
            brainarea2 = [brainarea2;1];
        elseif ~isempty(regexp(brainarea{b},'bic'))
            brainarea2 = [brainarea2;2];
        elseif  ~isempty(regexp(brainarea{b},'POST'))
            brainarea2 = [brainarea2;3];
        elseif  ~isempty(regexp(brainarea{b},'dhc'))
            brainarea2 = [brainarea2;4];
        elseif  ~isempty(regexp(brainarea{b},'VIS'))
            brainarea2 = [brainarea2;5];
        elseif  ~isempty(regexp(brainarea{b},'other'))
            brainarea2 = [brainarea2;6];

        else
            brainarea2 = [brainarea2;0];
        end
    end
end
%% find genotype id
if loaddataset == 0
    genotype2 = [];
    for b = 1:length(genotype)
        if ~isempty(regexp(genotype{b},'PO'))
            genotype2 = [genotype2;0];%PO
        else
            genotype2 = [genotype2;1];%Mus
        end
    end
end
%% collect all Data
if loaddataset == 1
    load(fullfile(pProject,datasetname))
else
    allDATA = cell(length(totake),1);
    for t = 1:length(totake)
        if mod(t,50)==0
            disp(['done ',int2str(t)])
        end
        clear DATA
        load(fullfile(pData,List_Neuropixels_singleCells{totake(t),1}),'DATA')
        allDATA{t} = DATA.spikes;
    end
end
%% sort
if loaddataset == 0
    [s1,s2] = sortrows(date_exp);
    date_exp = date_exp(s2,:);
    brainarea2 = brainarea2(s2,:);
    brainarea = brainarea(s2,:);
    allDATA = allDATA(s2,:);
    YPOSs = YPOSs(s2,:);
    quality = quality(s2,:);
    totake = totake(s2,:);
    genotype2 = genotype2(s2,:);
    genotype = genotype(s2,:);
    save(fullfile(pProject,datasetname),'allDATA','date_exp','brainarea',...,
        'brainarea2','YPOSs','quality','totake','genotype','genotype2')
end
%% collect necessary stimulus info
experimentID = zeros(length(totake),1);
eid = 0; old_date_exp = '000000_000000000';
for t = 1:length(totake)
    curr_date_exp = date_exp(t,:);
    if sum(old_date_exp == curr_date_exp)==16
        experimentID(t) = eid;
    else
        eid = eid+1;
        experimentID(t) = eid;
    end
    old_date_exp = curr_date_exp;
end
NoE = unique(experimentID);
expInfo = cell(length(NoE),1);
for n = 1:length(NoE)
    first = find(experimentID==NoE(n)); first = first(1);
    clear DATA META BEHV
    load(fullfile(pData,List_Neuropixels_singleCells{totake(first),1}))
    expInfo{n,1} = DATA.stimuli.ND;
    expInfo{n,2} = DATA.stimuli.IDs;
    expInfo{n,3} = DATA.stimuli.timing.glx;
    expInfo{n,4} = DATA.stimuli.timing.bonsai;
    expInfo{n,5} = DATA.stimuli.timing.neurotar;
    if isfield(DATA.stimuli,'photodiode')
        expInfo{n,6} = DATA.stimuli.photodiode;
    end
    expInfo{n,7} = DATA.stimuli.names;
    load(fullfile(pData,['BEHV_',List_Neuropixels_singleCells{totake(first),1}(1:16)]))
    expInfo{n,8} = BEHV.speed_orig;
end
%% activity plots spont
area1 = 1; a1 = 'Pbg';
% area2 = 2; a2 = 'bic';
% area2 = 5; a2 = 'VIS';
area2 = 6; a2 = 'other';

binSizeN = 0.02; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
D = 30000*60*5; % 10min
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];


collsSC_ND3 = zeros(length(find(brainarea2==1)),length(edges)-1);
colldSC_ND3 = zeros(length(find(brainarea2==2)),length(edges)-1);
SpS_sSC3 = zeros(length(find(brainarea2==1)),1);
SpS_dSC3 = zeros(length(find(brainarea2==2)),1);
cnt = 0;cnt2 = 0;
for d = 1:length(allDATA)

    eid = experimentID(d);
    StimOnset_spikes = expInfo{eid,3};
    ND3start = round(StimOnset_spikes{1}(1)-5*60*30000);

    if brainarea2(d)==area1 %choose brain areas
        cnt = cnt+1;
        times = allDATA{d};
        tmp = find(times>=ND3start);
        times = times(tmp);
        times = times - ND3start + 1;
        tmp = find(times<D);
        times = times(tmp);
        fr = histcounts(times,edges);
        collsSC_ND3(cnt,:) = fr;
        SpS_sSC3(cnt) = length(times);

    elseif brainarea2(d)==area2 %choose brain areas
        cnt2 = cnt2+1;
        times = allDATA{d};
        tmp = find(times>=ND3start);
        times = times(tmp);
        times = times - ND3start + 1;
        tmp = find(times<D);
        times = times(tmp);
        fr = histcounts(times,edges);
        colldSC_ND3(cnt2,:) = fr;
        SpS_dSC3(cnt2) = length(times);

    end
end

figure

ttls = {a1,a2};

cnt = 0;
for nd = 1
    for b = 1:2
        cnt = cnt+1;
        subplot(2,2,(nd-1)*2+b)
        if nd == 1
            if b == 1
                data = collsSC_ND3;
            else
                data = colldSC_ND3;
            end
        else
            if b == 1
                data = collsSC_ND0;
            else
                data = colldSC_ND0;
            end
        end
        S = sum(data,2);
        [s1,s2] = sort(S,'descend');
        tmp = find(s1>0);
        imagesc(data(s2(tmp),:),[0 5])
        set(gca,'colormap',flipud(gray))
        title(ttls{cnt})
    end
end

figure
SpS_dSC3 = SpS_dSC3(find(SpS_dSC3>0));
SpS_sSC3 = SpS_sSC3(find(SpS_sSC3>0));

hs3 = histcounts(SpS_sSC3./600,0:0.5:15);%per sec
hd3 = histcounts(SpS_dSC3./600,0:0.5:15);%per sec
plot(hs3./sum(hs3),'-k')
hold on
plot(hd3./sum(hd3),'--k')
xlabel('spikes/sec')
ylabel('%cells')
legend(a1,a2,'interpreter','none')

%% some stupid pca
binSizeN = 5; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
D = 30000*60*5; % 10min
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];


acollsSC_ND3 = zeros(length(find(brainarea2==1)),length(edges)-1);
acolldSC_ND3 = zeros(length(find(brainarea2==2)),length(edges)-1);
acollsSC_ND0 = zeros(length(find(brainarea2==1)),length(edges)-1);
acolldSC_ND0 = zeros(length(find(brainarea2==2)),length(edges)-1);

cnt = 0;cnt2 = 0;
for d = 1:length(allDATA)

    eid = experimentID(d);
    StimOnset_spikes = expInfo{eid,3};
    ND0start = round(StimOnset_spikes{2}(1)-5*60*30000);%10min
    ND3start = round(StimOnset_spikes{1}(1)-5*60*30000);

    if brainarea2(d)==1 %cortex
        cnt = cnt+1;
        times = allDATA{d};
        tmp = find(times>=ND3start);
        times = times(tmp);
        times = times - ND3start + 1;
        tmp = find(times<D);
        times = times(tmp);
        fr = histcounts(times,edges);
        acollsSC_ND3(cnt,:) = fr;
        times = allDATA{d};
        tmp = find(times>=ND0start);
        times = times(tmp);
        times = times - ND0start + 1;
        tmp = find(times<D);
        times = times(tmp);
        fr = histcounts(times,edges);
        acollsSC_ND0(cnt,:) = fr;
    elseif brainarea2(d)==2 %cortex
        cnt2 = cnt2+1;
        times = allDATA{d};
        tmp = find(times>=ND3start);
        times = times(tmp);
        times = times - ND3start + 1;
        tmp = find(times<D);
        times = times(tmp);
        fr = histcounts(times,edges);
        acolldSC_ND3(cnt2,:) = fr;
        times = allDATA{d};
        tmp = find(times>=ND0start);
        times = times(tmp);
        times = times - ND0start + 1;
        tmp = find(times<D);
        times = times(tmp);
        fr = histcounts(times,edges);
        acolldSC_ND0(cnt2,:) = fr;
    end
end

data = [acollsSC_ND3./repmat(sum(acollsSC_ND3')',1,size(acollsSC_ND3,2));...,
    acollsSC_ND0./repmat(sum(acollsSC_ND0')',1,size(acollsSC_ND3,2));...,
    acolldSC_ND3./repmat(sum(acolldSC_ND3')',1,size(acollsSC_ND3,2));...,
    acolldSC_ND0./repmat(sum(acolldSC_ND0')',1,size(acollsSC_ND3,2))];
[coeff,score,latent] = pca(data); %columns are principal components

[s1,s2] = sort(score(:,1));

%% looming responses
binSizeN = 0.1; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
D = 30000*4; % 30
prestim = 30000;
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];
D2 = 30000*3;
edges2 = [1:steps:D2+1];

stimone = 31;goodthr = 3;
stimtwo = 430;
areaname = {'VIS','dhc','POST','bic','PBG','ll'}; %(other might be lateral lemniscus, auditory)
doZ = 1; mxfrng = 4.5;%4
mnfrng = -1;
sortthem = 0;
saveit = 0;

ALL_ND3 = []; acnt = 0; ALL_Second = [];
ALL_POS1 = []; ALL_POS2 = [];
BORDERS1 = 0; BORDERS2 = 0;
for aa = [6 5 4 3 2 7 ]%[6 5 4 3 2 7]
    acnt = acnt+1;
    LOOM = []; CHIRP = []; LOOM2 = [];
    pos1 = []; pos2 = [];
    for d = 1:length(allDATA)
        eid = experimentID(d);
        if brainarea2(d)<aa && brainarea2(d)>aa-2 %1=sSC, 2 = dSC, 3 = PAG, 4 = cortex
            % return
            curr = allDATA{d};
            currp = YPOSs{d};

            StimOnset_spikes = expInfo{eid,3};
            stimTypes = expInfo{eid,2};
            for s = 1%ND3
                sts = find(stimTypes{s}==stimone);%looming
                tmp = find(stimTypes{s}==stimone+10);
                sts = [sts; tmp];
                for o = 1:length(sts)
                    st = StimOnset_spikes{s}(sts(o))-prestim;
                    tmp = find(curr>=st);
                    times = curr(tmp);
                    times = times - st + 1;
                    tmp = find(times<D);
                    times = times(tmp);
                    fr = histcounts(times,edges);
                    fr = fr.*1/binSizeN;
                    preda = fr(:,1:1/binSizeN-1);
                    bck = mean(preda);
                    st = std(preda);
                    if doZ == 1
                        fr = (fr - bck)./st;
                    else
                        fr = fr-bck;
                    end
                    % fr = smooth(fr,3)';
                    LOOM = [LOOM;fr];
                    pos1 = [pos1;currp];
                end
            end
            for s = 1
                sts = find(stimTypes{s}==stimtwo);%looming
                if stimtwo>100
                    stimtwo2 = stimtwo+100;
                else
                    stimtwo2 = stimtwo+10;
                end
                tmp = find(stimTypes{s}==stimtwo2);
                sts = [sts; tmp];
                for o = 1:length(sts)
                    st = StimOnset_spikes{s}(sts(o))-prestim;
                    tmp = find(curr>=st);
                    times = curr(tmp);
                    times = times - st + 1;
                    tmp = find(times<D2);
                    times = times(tmp);
                    fr = histcounts(times,edges2);
                    fr = fr.*1/binSizeN;
                    preda = fr(:,1:1/binSizeN-1);
                    bck = mean(preda);
                    st = std(preda);
                    if doZ == 1
                        fr = (fr - bck)./st;
                    else
                        fr = fr-bck;
                    end
                    CHIRP = [CHIRP;fr];
                    pos2 = [pos2;currp];
                end

            end


        end
    end

    figure('position',[488 177.8000 796.2000 484.2000])
    set(0,'DefaultAxesFontName','Arial')

    col = [0 0 0;73 156 200];col = col./255;
    for nd = 1
        subplot(2,3,nd)
        data = LOOM;



        good = find(~isnan(data(:,1)));
        mx = max(data(good,1/binSizeN:2/binSizeN),[],2);
        good2 = find(mx>goodthr);
        good = good(good2);
        BORDERS1 = [BORDERS1 BORDERS1(end)+length(good)];
        if sortthem == 1
            [s1,s2] = sort(mx(good2),'descend');
        else
            s2 = length(good2):-1:1;
        end
        if doZ == 1
            imagesc(data(good(s2),:),[0 5])
        else
            imagesc(data(good(s2),:),[0 10])
        end
        colmapnew = cmocean('balance',120,'pivot',0);
        colormap(gca,flipud(gray))
        % set(gca,'plotboxaspectratio',[1 1/300*length(good) 1])
        hold on
        plot([1/binSizeN 1/binSizeN],[0.5 length(good)+0.5],'-m')
        plot([2/binSizeN 2/binSizeN],[0.5 length(good)+0.5],'-m')
        cpos = pos1(good(s2));
        set(gca,'ytick',round(1:length(good)/10:length(good)),'yticklabel',cpos(round(1:length(good)/10:length(good))))
        set(gca,'xtick',[1/binSizeN:1/binSizeN:size(data,2)],'xticklabel',[1:size(data,2)*binSizeN])
        set(gca, 'TickDir', 'out');
        % axis off
        title([areaname{acnt},' - ',int2str(length(good)),' trials from ',int2str(length(unique(cpos))),' cells'])

        subplot(2,3,3)
        gdata = data(good,:);

        numBootstraps = 1000;
        alpha = 0.05; % 95% Confidence Interval
        [N,B] = size(gdata);
        bootMeans = zeros(numBootstraps, B);

        % --- Resampling Loop ---
        for i = 1:numBootstraps
            % Resample trial indices with replacement
            bootIdx = randi(N, [N, 1]);
            % Calculate the mean across the resampled trials
            bootMeans(i, :) = mean(gdata(bootIdx, :), 1);
        end

        % --- Calculate Percentiles ---
        lowerCI = prctile(bootMeans, 100 * (alpha / 2), 1);
        upperCI = prctile(bootMeans, 100 * (1 - alpha / 2), 1);


        patch([1:B B:-1:1],[lowerCI fliplr(upperCI)],'b','facecolor','b','edgecolor','b','facealpha',0.3,'edgealpha',0.)
        hold on
        plot(mean(data(good,:)),'-','color',col(nd,:),'linewidth',2)
        hold on
        if doZ == 1
            plot([1/binSizeN 1/binSizeN],[mnfrng mxfrng],'-m')
            plot([2/binSizeN 2/binSizeN],[mnfrng mxfrng],'-m')
            axis([0 size(data,2) mnfrng mxfrng])
        else
            plot([1/binSizeN 1/binSizeN],[0 50],'-m')
            plot([2/binSizeN 2/binSizeN],[0 50],'-m')
            axis([0 size(data,2) 0 max(mean(data(good,:)))+0.5])
        end
        set(gca,'xtick',[1/binSizeN:1/binSizeN:size(data,2)],'xticklabel',[1:size(data,2)*binSizeN])
        xlabel('time (sec)')
        if doZ == 1
            ylabel('mean neural activity (z-score)')
        else
            ylabel('mean firing rate (spks/sec)')
        end
        set(gca, 'TickDir', 'out');

        ALL_ND3 = [ALL_ND3;data(good(s2),:)];
        ALL_POS1 = [ALL_POS1;cpos];

        subplot(2,3,nd+3)
        data = CHIRP;
        preda = data(:,1:1/binSizeN-1);
        bck = mean(preda,2);
        st = std(preda,[],2);

        good = find(~isnan(data(:,1)));
        mx = max(data(good,1/binSizeN:2/binSizeN),[],2);
        good2 = find(mx>goodthr);
        good = good(good2);
        BORDERS2 = [BORDERS2 BORDERS2(end)+length(good)];
        if sortthem == 1
            [s1,s2] = sort(mx(good2),'descend');
        else
            s2 = length(good2):-1:1;
        end
        if doZ == 1
            imagesc(data(good(s2),:),[0 5])
        else
            imagesc(data(good(s2),:),[0 10])
        end
        % set(gca,'plotboxaspectratio',[1 1/300*length(good) 1])

        colmapnew = cmocean('balance',120,'pivot',0);
        colormap(gca,flipud(gray))
        hold on
        plot([1/binSizeN 1/binSizeN],[0.5 length(good)+0.5],'-m')
        cpos = pos2(good(s2));
        if length(good)>10
            set(gca,'ytick',round(1:length(good)/10:length(good)),'yticklabel',cpos(round(1:length(good)/10:length(good))))
        else
            set(gca,'ytick',1:length(good),'yticklabel',cpos)

        end
        set(gca,'xtick',[1/binSizeN:1/binSizeN:size(data,2)],'xticklabel',[1:size(data,2)*binSizeN])
        set(gca, 'TickDir', 'out');
        title([areaname{acnt},' - ',int2str(length(good)),' trials from ',int2str(length(unique(cpos))),' cells'])

        subplot(2,3,6)
        if ~isempty(good)
            gdata = data(good,:);

            numBootstraps = 1000;
            alpha = 0.05; % 95% Confidence Interval
            [N,B] = size(gdata);
            bootMeans = zeros(numBootstraps, B);

            % --- Resampling Loop ---
            for i = 1:numBootstraps
                % Resample trial indices with replacement
                bootIdx = randi(N, [N, 1]);
                % Calculate the mean across the resampled trials
                bootMeans(i, :) = mean(gdata(bootIdx, :), 1);
            end

            % --- Calculate Percentiles ---
            lowerCI = prctile(bootMeans, 100 * (alpha / 2), 1);
            upperCI = prctile(bootMeans, 100 * (1 - alpha / 2), 1);


            patch([1:B B:-1:1],[lowerCI fliplr(upperCI)],'b','facecolor','b','edgecolor','b','facealpha',0.3,'edgealpha',0.3)
            hold on
            plot(mean(data(good,:)),'-','color',col(nd,:),'linewidth',2)
            hold on
            if doZ == 1
                plot([1/binSizeN 1/binSizeN],[mnfrng mxfrng],'-m')
                axis([0 size(data,2) mnfrng mxfrng])
            else
                plot([1/binSizeN 1/binSizeN],[0 50],'-m')
                axis([0 size(data,2) 0 max(mean(data(good,:)))+0.5])
            end
            set(gca,'xtick',[1/binSizeN:1/binSizeN:size(data,2)],'xticklabel',[1:size(data,2)*binSizeN])
            xlabel('time (sec)')
            if doZ == 1
                ylabel('mean neural activity (z-score)')
            else
                ylabel('mean firing rate (spks/sec)')
            end
            set(gca, 'TickDir', 'out');
            ALL_Second = [ALL_Second;data(good(s2),:)];
            ALL_POS2 = [ALL_POS2;cpos];
        end

    end




    fontsize(gcf,scale=0.8)
    if saveit == 1
        saveas(gcf,fullfile(pSave,['meanZscore_respondingCells_',areaname{acnt},'_threshold',int2str(goodthr),'.svg']))
    end
end
figure;
set(0,'DefaultAxesFontName','Arial')
subplot(1,2,1)
imagesc(ALL_ND3,[0 mxfrng])
colmapnew = cmocean('balance',120,'pivot',0);
colormap(gca,flipud(gray))
hold on
for b = 2:length(BORDERS1)-1
    plot([0.5 size(ALL_ND3,2)+0.5],[BORDERS1(b) BORDERS1(b)],'-b')
end
plot([1/binSizeN 1/binSizeN],[0.5 size(ALL_ND3,1)+0.5],'-m')
plot([2/binSizeN 2/binSizeN],[0.5 size(ALL_ND3,1)+0.5],'-m')
% colmapnew = cmocean('balance',120,'pivot',0);
% colormap(gca,colmapnew)
set(gca,'ytick',round(1:size(ALL_ND3,1)/30:size(ALL_ND3,1)),'yticklabel',ALL_POS1(round(1:size(ALL_ND3,1)/30:size(ALL_ND3,1))))
set(gca,'xtick',[1/binSizeN:1/binSizeN:size(ALL_ND3,2)],'xticklabel',[1:size(ALL_ND3,2)*binSizeN])
set(gca, 'TickDir', 'out');
subplot(1,2,2)
imagesc(ALL_Second,[0 mxfrng])
colmapnew = cmocean('balance',120,'pivot',0);
colormap(gca,flipud(gray))
% colmapnew = cmocean('balance',120,'pivot',0);
% colormap(gca,colmapnew)
hold on
for b = 2:length(BORDERS2)-1
    plot([0.5 size(ALL_ND3,2)+0.5],[BORDERS2(b) BORDERS2(b)],'-b')
end
plot([1/binSizeN 1/binSizeN],[0.5 size(ALL_Second,1)+0.5],'-m')
set(gca,'ytick',round(1:size(ALL_Second,1)/30:size(ALL_Second,1)),'yticklabel',ALL_POS2(round(1:size(ALL_Second,1)/30:size(ALL_Second,1))))
set(gca,'xtick',[1/binSizeN:1/binSizeN:size(ALL_Second,2)],'xticklabel',[1:size(ALL_Second,2)*binSizeN])
set(gca, 'TickDir', 'out');
if saveit == 1
    % saveas(gcf,fullfile(pSave,['meanZscore_respondingCells_','threshold',int2str(goodthr),'.svg']))
end

%% elicited behavior
% plot peri-loom and peri-escape firing for trials with and without escape
binSizeN = 0.05; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
corrfct = binSizeN/0.02;
D = 30000*5; % 30
prestim = 30000;
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];
steps2 = binSizeN*SFnt;
edges2 = [1:steps2:D/SFglx*SFnt+1];

arnms = {'PBG','bic','POST','dhc','VIS','ll'};

ar2take =1;%1-pbg, 2-bic, 3-post, 4-dhc, 5-vis, 6-other (lat lem)
stim1 = 31; %31 is loom, 430 is sweep
nd = 1;%1 = ND3, 2 = ND0
goodthr = 1;%1 or 2
runthreshold = 40;
runthreshold2 = 10;%20

allAttention = 1;
saveit = 0;

if stim1 == 33
    prestim = 15000;
end

LOOM = []; DIMM = []; loomG = [];dimmG = []; loomID = []; dimmID = [];
NONE = []; noneG = []; noneID = [];
RUNloom = []; RUNdimm =[];RUNnone=[];
for d = 1:length(allDATA)
    eid = experimentID(d);
    if brainarea2(d)<ar2take+1 && brainarea2(d)>ar2take-1 %1=sSC, 2 = dSC, 3 = PAG, 4 = cortex
        % return
        curr = allDATA{d};
        StimOnset_spikes = expInfo{eid,3};
        StimOnset_neurotar = expInfo{eid,5};
        stimTypes = expInfo{eid,2};
        running = expInfo{eid,8};
        stimnow = stim1;
        startglx = expInfo{eid,3}{1}(1)/SFglx;%in sec
        startntr = expInfo{eid,5}{1}(1)/SFnt;%in sec
        firstspike = (startglx-startntr)*SFglx;
        if firstspike<0
            firstspike = 1;
            firstnt = (startntr-startglx)*SFnt;
        else
            firstnt = 1;
        end
        running = running(firstnt:end);

        sts = find(stimTypes{nd}==stimnow);%
        tmp = find(stimTypes{nd}==stimnow+10);
        sts = [sts; tmp];
        for o = 1:length(sts)
            st = StimOnset_spikes{nd}(sts(o))-prestim;
            tmp = find(curr>=st);
            times = curr(tmp);
            times = times - st + 1;
            tmp = find(times<D);
            times = times(tmp);
            fr = histcounts(times,edges);

            stn = round(StimOnset_neurotar{nd}(sts(o))-prestim/SFglx*SFnt);
            sp = running(stn:round(stn+D/SFglx*SFnt));
            frr = resample(sp,length(edges2)-1,length(sp));

            tmp = find(frr(50/corrfct:180/corrfct)>7);
            if isempty(tmp)
                co = 1; %no running
            else
                tmp = find(frr(50/corrfct:180/corrfct)>runthreshold);
                rng = 50/corrfct:180/corrfct;
                if ~isempty(tmp)
                    % return
                    is_zero = (frr(50/corrfct:180/corrfct)>runthreshold-10);
                    zero_regions = bwlabel(is_zero);
                    region_lengths = regionprops(zero_regions, 'Area');
                    region_lengths = [region_lengths.Area];
                    tmp = find(region_lengths >= 25/corrfct);
                end
                if allAttention == 1
                    tmp2 = 1:5;
                else
                    tmp2 = find(frr(25/corrfct:49/corrfct)<median(frr(rng(tmp)))/3);
                end
                if ~isempty(tmp) && length(tmp2)>3
                    co = 2; %escape
                elseif ~isempty(find(frr(50/corrfct:180/corrfct)>runthreshold2))
                    co = 3; %some movement
                end
            end

            if co == 1
                LOOM = [LOOM;fr];
                loomG = [loomG;genotype2(d)];
                RUNloom = [RUNloom;frr];
                loomID = [loomID;d];
            elseif co == 2
                DIMM = [DIMM;fr];
                dimmG = [dimmG;genotype2(d)];
                RUNdimm = [RUNdimm;frr];
                dimmID = [dimmID;d];
            elseif co == 3
                NONE = [NONE;fr]; noneG = [noneG;genotype2(d)];
                noneID = [noneID;d];
                RUNnone = [RUNnone;frr];
            end
        end


    end
end

%Loom contains trials without movment
%Dimm contains trials with escape
figure('position',[1 913 1920 956.8000])
col = 'rk';
for g = 0
    subplot(4,4,1+g*3)
    % no escape and no running
    curr = find(loomG==g);
    data = LOOM(curr,:);
    IDloom = loomID(curr,:);
    rundataLoom = RUNloom(curr,:);
    if stim1 == 33
        preda = data(:,1:0.5/binSizeN-1);
    else
        preda = data(:,1:1/binSizeN-1);
    end
    bck = mean(preda,2);
    st = std(preda,[],2);
    data = (data - repmat(bck,1,size(data,2)))./repmat(st,1,size(data,2));
    tmp = find(data==inf); data(tmp) = NaN;
    good = find(~isnan(data(:,1)));
    mx = max(data(good,1/binSizeN:2/binSizeN),[],2);
    good2 = find(mx>goodthr);
    good = good(good2);
    datal = data(good,:);
    IDloom = IDloom(good,:);
    datarunLoom = rundataLoom(good,:);

    curr = find(dimmG==g);
    data = DIMM(curr,:);
    rundata = RUNdimm(curr,:);
    IDdimm = dimmID(curr,:);
    if stim1 == 33
        preda = data(:,1:0.5/binSizeN-1);
    else
        preda = data(:,1:1/binSizeN-1);
    end
    bck = mean(preda,2);
    st = std(preda,[],2);
    data = (data - repmat(bck,1,size(data,2)))./repmat(st,1,size(data,2));
    tmp = find(data==inf); data(tmp) = NaN;
    good = find(~isnan(data(:,1)));
    mx2 = max(data(good,1/binSizeN:2/binSizeN),[],2);
    good2 = find(mx2>goodthr);
    good = good(good2);
    datad = data(good,:);
    datarun = rundata(good,:);
    IDdimm = IDdimm(good,:);
    MR = mean(datarun(:,50/corrfct:100/corrfct)');
    nomov = find(MR<7); %these are trials without run during first loom
    escprs = find(MR>=7);%these are the others

     numBootstraps = 1000;
        alpha = 0.05; % 95% Confidence Interval
        gdata = datad(escprs,:);
        [N,B] = size(gdata);
        bootMeans = zeros(numBootstraps, B);

        % --- Resampling Loop ---
        for i = 1:numBootstraps
            % Resample trial indices with replacement
            bootIdx = randi(N, [N, 1]);
            % Calculate the mean across the resampled trials
            bootMeans(i, :) = mean(gdata(bootIdx, :), 1);
        end

        % --- Calculate Percentiles ---
        lowerCI = prctile(bootMeans, 100 * (alpha / 2), 1);
        upperCI = prctile(bootMeans, 100 * (1 - alpha / 2), 1);


    plot(smooth(nanmean(datad(nomov,:)),5),'-m')
    hold on
       patch([1:B B:-1:1],[lowerCI fliplr(upperCI)],'g','facecolor','g','edgecolor','g','facealpha',0.3,'edgealpha',0.3)
     gdata = datal;
        [N,B] = size(gdata);
        bootMeans = zeros(numBootstraps, B);
     for i = 1:numBootstraps
            % Resample trial indices with replacement
            bootIdx = randi(N, [N, 1]);
            % Calculate the mean across the resampled trials
            bootMeans(i, :) = mean(gdata(bootIdx, :), 1);
     end
       lowerCI = prctile(bootMeans, 100 * (alpha / 2), 1);
        upperCI = prctile(bootMeans, 100 * (1 - alpha / 2), 1);
            patch([1:B B:-1:1],[lowerCI fliplr(upperCI)],'k','facecolor','k','edgecolor','k','facealpha',0.3,'edgealpha',0.3)
      plot(smooth(nanmean(datad(escprs,:)),5),'-g')

            plot(smooth(nanmean(datal),5),'-','color','k')
    legend('later escape','escape during first loom','no movement')
    if g == 0
        title('KO')
    else
        title('WT')
    end

    subplot(4,4,7)
    plot(smooth(nanmean(datal),5),'--','color',col(g+1))%no escape
    hold on
    plot(smooth(nanmean(datad),5),'-','color',col(g+1))%with escape
    legend('KO no escape','KO all escape','WT no escape','WT all escape')

    % subplot(4,4,2)
    mxl = max(datal(:,1/binSizeN:2/binSizeN),[],2);
    mxd = max(datad(:,1/binSizeN:2/binSizeN),[],2);
    take = intersect(IDloom,IDdimm); %find cells that experienced both types of events
    mxl2 = []; mxd2 = [];
    for t = 1:length(take)
        tmp = find(IDloom==take(t));
        tmp2 = find(IDdimm==take(t));
        mxl2 = [mxl2;nanmedian(mxl(tmp)) ];
        mxd2 = [mxd2;nanmedian(mxd(tmp2)) ];
    end
    % scatter(mxl2,mxd2,5,col(g+1))
    % hold on
    % plot([0 50],[ 0 50],'-k')
    % xlabel('max response no escape')
    % ylabel('max response escape')
    % axis([0 50 0 50])
    % title('only neurons that experienced & fired during both')

    subplot(4,4,9)
    currDatad = []; currDatal = [];
    for t = 1:length(take)
        tmp = find(IDloom==take(t));
        tmp2 = find(IDdimm==take(t));
        currDatad = [currDatad;datad(tmp2,:)];
        currDatal = [currDatal;datal(tmp,:)];
    end
    plot(smooth(mean(currDatad),5),'-','color',col(g+1))
    hold  on
    plot(smooth(mean(currDatal),5),'--','color',col(g+1))
    title('neurons that experience both escape and none')

    subplot(4,4,9)
    currDatad = []; currDatal = [];
    currRund = []; currRunl = [];
    currDatad2 = []; currDatal2 = [];
    minusVis = [];
    for t = 1:length(take)
        tmp = find(IDloom==take(t));
        tmp2 = find(IDdimm==take(t));
        currDatad = [currDatad;datad(tmp2,:)];
        currDatal = [currDatal;datal(tmp,:)];
        currDatad2 = [currDatad2;mean(datad(tmp2,:),1)];
        currDatal2 = [currDatal2;mean(datal(tmp,:),1)];

        minusVis = [minusVis;datad(tmp2,:)-repmat(mean(datal(tmp,:),1),length(tmp2),1)];


        preda = datarunLoom(tmp,1/binSizeN:end);
        bck = mean(mean(preda,2));
        st = mean(std(preda,[],2));
        drd = (datarun(tmp2,:) - repmat(bck,length(tmp2),size(datarun,2)))./repmat(st,length(tmp2),size(datarun,2));
        drl = (datarunLoom(tmp,:) - repmat(bck,length(tmp),size(datarunLoom,2)))./repmat(st,length(tmp),size(datarunLoom,2));
        currRund = [currRund;datarun(tmp2,:)];
        currRunl = [currRunl;datarunLoom(tmp,:)];

    end

    % minusVIS = currDatad2-currDatal2;%subtract pure visual response
    stim = zeros(1,size(datad,2));
    % stim(50:75) = 1; stim(100:125) = 1;
    if stim1 == 33
        stim(25:38) = 0:1/13:1; stim(39:50) = 1;
        stim(75:88) = 0:1/13:1; stim(89:100) = 1;
    else
        stim(50:63) = 0:1/13:1; stim(64:75) = 1;
        stim(100:113) = 0:1/13:1; stim(114:125) = 1;
    end
    Rvis = []; Rrun = [];
    for j = 1:size(minusVis,1)
        if stim1 == 33
            r = corr(minusVis(j,1:150/corrfct)',stim(1:150/corrfct)','type','Spearman');
        else
            r = corr(minusVis(j,25/corrfct:175/corrfct)',stim(25/corrfct:175/corrfct)','type','Spearman');
        end
        Rvis = [Rvis;r];
        if stim1 == 33
            r = corr(minusVis(j,1:150/corrfct)',currRund(1:150/corrfct)','type','Spearman');
        else
            r = corr(minusVis(j,25/corrfct:175/corrfct)',currRund(25/corrfct:175/corrfct)','type','Spearman');
        end
        Rrun = [Rrun;r];
    end

    % plot(smooth(mean(currDatad),5),'-','color',col(g+1))
    % hold  on
    % plot(smooth(mean(currDatal),5),'--','color',col(g+1))
    plot(smooth(mean(minusVis),5),':','color',col(g+1))
    plot(smooth(mean(currRund),5)./max(smooth(mean(currRund),5)),'-b')
    % title('neurons that experience both escape and none')



    subplot(4,4,3)
    if ~isempty(Rvis)
        % c = cdfplot((Rvis-Rrun)./(Rvis+Rrun));
        % set(c,'color',col(g+1))
        RR = Rvis-Rrun;
        [s1,s2] = sort(RR);
        % [s1,s2] = sort(Rvis);
        % plot(s1,'-','color',col(g+1))
        plot(Rvis(s2),'-','color',col(g+1))
        hold on
        plot(Rrun(s2),'--','color',col(g+1))
        hold on
    end
    xlabel('# cells')
    ylabel('corr. coeff R')
    title('running (--) and visual(-) corr. of residuals')

    subplot(4,4,2)
    tmp = find(RR>0);
    plot(smooth(mean(minusVis(tmp,:)),5),'-','color',col(g+1))
    hold on
    plot(smooth(mean(currRund(tmp,:)),5)./max(smooth(mean(currRund(tmp,:)),5)),'-b')

    % if ~isempty(mxl2)
    % pidx = (mxl2-mxd2)./(mxl2+mxd2);
    % c = cdfplot(pidx);
    % set(c,'color',col(g+1))
    % hold on
    % xlabel('pref. index (none-escp)/(none+escp)')
    % hold on
    % plot([0 0],[0 1],'-k')
    % axis([-1 1 0 1])
    % end
    %
    %  mxl = max(datal(:,1/binSizeN:2/binSizeN),[],2);
    % mxd = max(datad(:,1/binSizeN:2/binSizeN),[],2);


    subplot(4,4,5)


    c = cdfplot(mxl);
    set(c,'color','k')
    if g==1
        set(c,'linestyle','--')
    end
    hold on
    if ~isempty(mxd) && ~isempty(escprs)
        c = cdfplot(mxd(escprs));
        set(c,'color','g')
        if g==1
            set(c,'linestyle','--')
        end
        if ~isempty(nomov)
            c = cdfplot(mxd(nomov));
            set(c,'color','m')
            if g==1
                set(c,'linestyle','--')
            end
        end
    end
    title(' peak responses')
    xlabel('peak (z-score)')
    axis([0 40 0 1])

    % subplot(4,3,5)
    %    c = cdfplot(mxl);
    %    set(c,'linestyle','--','color',col(g+1))
    %    hold on
    %    if ~isempty(mxd)
    %     c = cdfplot(mxd);
    %    set(c,'linestyle','-','color',col(g+1))
    %     else
    %        plot([0 0],[0 0],'-','color',col(g+1))
    %    end
    %    title(' peak responses')
    %    xlabel('peak (z-score)')
    %    axis([0 40 0 1])
    %    text(20,0.4+g*0.1,['median = ',num2str(nanmedian(mxl))],'color',col(g+1))
    % text(20,0.1+g*0.1,['median = ',num2str(nanmedian(mxd))],'Color',col(g+1))
    %  legend('KO no escape','KO escape','WT no escape','WT escape')

    subplot(4,4,8)
    sxl = sum(datal(:,1/binSizeN:3/binSizeN),2);
    sxd = sum(datad(:,1/binSizeN:3/binSizeN),2);
    c = cdfplot(sxl);
    set(c,'linestyle','--','color',col(g+1))
    hold on
    if ~isempty(sxd)
        c = cdfplot(sxd);
    else
        plot([0 0],[0 0],'-','color',col(g+1))
    end
    set(c,'color',col(g+1))
    title('AUC ')
    legend('KO no escape','KO escape','WT no escape','WT escape')


    subplot(4,4,10+g)
    imagesc([unique(datarun(nomov,:),'rows');unique(datarun(escprs,:),'rows')],[0 200])
    colmapnew = cmocean('balance',120,'pivot',runthreshold);
    set(gca,'colormap',colmapnew)

    if g == 0
        subplot(4,4,6)
    else
        subplot(4,4,12)
    end
    imagesc([datad(escprs,:);datad(nomov,:);datal],[0 4])
    colmapnew = cmocean('balance',120,'pivot',0);
    set(gca,'colormap',flipud(gray))
    hold on
    plot([0.5 size(datad,2)+0.5],[length(escprs)+0.5 length(escprs)+0.5],'-k')
    plot([0.5 size(datad,2)+0.5],[length(escprs)+length(nomov)+0.5 length(escprs)+length(nomov)+0.5],'-k')


    %correlate with behavior vs visual
    stim = zeros(1,size(datad,2));
    % stim(50:75) = 1; stim(100:125) = 1;
    stim(50/corrfct:63/corrfct) = 0:1/(13/corrfct):1; stim(64/corrfct:75/corrfct) = 1;
    stim(100/corrfct:113/corrfct) = 0:1/(13/corrfct):1; stim(114/corrfct:125/corrfct) = 1;
    subplot(4,4,13)
    Rstill = [];
    for j = 1:size(datal,1)
        r = corr(datal(j,25/corrfct:175/corrfct)',stim(25/corrfct:175/corrfct)','type','Spearman');
        Rstill = [Rstill;r];
    end
    Rescp = [];
    for j = 1:size(datad,1)
        r = corr(datad(j,25/corrfct:175/corrfct)',stim(25/corrfct:175/corrfct)','type','Spearman');
        Rescp = [Rescp;r];
    end

    c = cdfplot(Rstill);
    set(c,'linestyle','--','color',col(g+1))
    hold on
    if ~isempty(Rescp)
        c = cdfplot(Rescp);
        set(c,'linestyle','-','color',col(g+1))
    end
    xlabel('correlation')
    title('visual')

    subplot(4,4,14)
    Rstillr = [];
    for j = 1:size(datal,1)
        r = corr(datal(j,25/corrfct:175/corrfct)',datarunLoom(j,25/corrfct:175/corrfct)','type','Spearman');
        Rstillr = [Rstillr;r];
    end
    Rescpr = [];
    for j = 1:size(datad,1)
        r = corr(datad(j,25/corrfct:175/corrfct)',datarun(j,25/corrfct:175/corrfct)','type','Spearman');
        Rescpr = [Rescpr;r];
    end
    c = cdfplot(Rstillr);
    set(c,'linestyle','--','color',col(g+1))
    hold on
    if ~isempty(Rescpr)
        c = cdfplot(Rescpr);
        set(c,'linestyle','-','color',col(g+1))
    end
    xlabel('correlation')
    title('running')

    subplot(4,4,15)
    scatter(Rstill,Rstillr,5,col(g+1))
    hold on
    plot([0 0],[-0.6 0.6],'-k')
    plot([-0.6 0.6],[0 0],'-k')
    xlabel('visual')
    ylabel('running')
    title('no run trials')

    subplot(4,4,16)
    scatter(Rescp,Rescpr,5,col(g+1))
    hold on
    plot([0 0],[-0.6 0.6],'-k')
    plot([-0.6 0.6],[0 0],'-k')
    xlabel('visual')
    ylabel('running')
    title('run trials')

end

if saveit == 1
if allAttention == 0
    saveas(gcf,fullfile(pSave,['escape_respondingCells_',arnms{ar2take},'_threshold',int2str(goodthr),'.svg']))
else
    saveas(gcf,fullfile(pSave,['running_respondingCells_',arnms{ar2take},'_threshold',int2str(goodthr),'.svg']))
end
end
%% spontaneous running events

areatodo = 3;
runthrsh = 40;

allSPIKE0 = []; allRUN0 = [];
allSPIKE3 = []; allRUN3 = [];
allnSPIKE0 = []; allnRUN0 = [];
allnSPIKE3 = []; allnRUN3 = [];
cellID0 = []; cellID3 = [];
cellID0n = []; cellID3n = [];
cellID0g = []; cellID3g = [];
cellID0ng = []; cellID3ng = [];
id = unique(experimentID);
allPos = []; allPosn = [];

binSizeN = 0.1; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
SFglx = 30000;
steps = binSizeN*SFglx;
D = 300000;
edges = [1:steps:D+1];
ucnt = 0;
for i = 1:length(id)
    tmp = find(experimentID == id(i));
    gtypenow = genotype2(tmp(1));
    running = expInfo{i,8};
    startglx = expInfo{i,3}{1}(1)/SFglx;%in sec
    startntr = expInfo{i,5}{1}(1)/SFnt;%in sec
    firstspike = (startglx-startntr)*SFglx;
    if firstspike<0
        firstspike = 1;
        firstnt = (startntr-startglx)*SFnt;
    else
        firstnt = 1;
    end

    unts = find(experimentID == id(i));

    tmp = find(brainarea2(unts)==areatodo);
    if ~isempty(tmp)
        unts = unts(tmp);
        posss = cell2mat(YPOSs(unts));
        dtexp = date_exp(unts(1),:);
        fl = dir(fullfile(pBase,dtexp(1:6),dtexp(8:end),'NPX','0*'));
        load(fullfile(fl.folder,fl.name,'metaProcessing'))
        load(fullfile(fl.folder,fl.name,'allTriggers'))


        endND3 = expInfo{i,3}{1}(end)+90000;

        % P = expInfo{i,9};

        STIM = zeros(ceil(endND3),1);
        for ss = 1
            stim =  expInfo{i,3}{ss};
            for j = 1:length(stim)
                STIM(stim(j):stim(j)+300000) = 1;
            end
        end


        for s = 1
            if s == 1
                start = firstspike;
                startN = firstnt;
                stop = endND3;
                stopN = endND3/SFglx.*SFnt;
            elseif s == 2
                start = startND0;
                startN = startND0/SFglx.*SFnt;
                stop = endND0;
                stopN = endND0/SFglx.*SFnt;
            end
            disp([int2str(s),' - ',num2str((stop-start)/30000/60)])

            P = STIM(start:stop);

            is_zero = (P == 0);
            zero_regions = bwlabel(is_zero);
            region_lengths = regionprops(zero_regions, 'Area');
            region_lengths = [region_lengths.Area];
            valid_regions = find(region_lengths >= 5);
            valid_indices = find(ismember(zero_regions, valid_regions));
            valid_indices2 = unique(round(valid_indices./30000.*400));
            valid_indices2 = valid_indices2(2:end);

            if length(running)<stopN
                runnow = running(startN:end);
            else
                runnow = running(startN:stopN);
            end
            if length(runnow)<valid_indices2(end)
                tmp = find(valid_indices2<length(runnow));
                valid_indices2 = valid_indices2(tmp);
            end
            runnow = runnow(valid_indices2);
            % run = resample(run,length(P)-1,length(run));

            moving = find(runnow>runthrsh);
            D = diff(moving);
            tmp = find(D>2000);
            onset = [moving(1) moving(tmp+1)];%in neurotar timing
            offset = [moving(tmp) moving(end)];

            moving = find(runnow<7);
            D = diff(moving);
            onset2 = [];
            for l = 4001:2000:length(D)-4000
                if isempty(find(D(l:l+4000)>1)) && isempty(find(runnow(moving(l-2000)-2000:moving(l-2000)+2000)>7))
                    onset2 = [onset2 moving(l-2000)];
                end
            end
            if length(onset2)>10
                onset2 = onset2(1:length(onset2)/10:end);
            end

            cucnt = ucnt;
            cucnt2 = ucnt;

            RUN = []; SPIKE = []; cid = [];rid = []; POS = [];
            gid = [];
            for o = 1:length(onset)
                if onset(o)+2000<length(runnow) && onset(o)-2000>1
                    R = runnow(onset(o)-2000:onset(o)+2000); %5sec
                    R = resample(R,length(edges)-1,length(R));
                    rid = [rid;o];
                    spks = [];
                    for u = 1:length(unts)
                        cucnt = cucnt+1;
                        cid = [cid;cucnt];
                        gid = [gid;gtypenow];
                        data = allDATA{unts(u)};
                        tmp = find(data>=onset(o)/SFnt*SFglx-150000);%-5sec
                        tmp2 = find(data(tmp)<=onset(o)/SFnt*SFglx+150000);
                        data = data(tmp(tmp2))-onset(o)/SFnt*SFglx+150000+1;
                        fr = histcounts(data,edges);
                        bck = mean(fr(1:2/binSizeN));
                        st = std(fr(1:2/binSizeN));
                        fr = (fr-bck)./st;
                        tmp = find(fr==Inf); fr(tmp) = NaN;
                        spks = [spks;fr];
                    end
                    cucnt = ucnt;
                    SPIKE = [SPIKE;spks];
                    RUN = [RUN;repmat(R,size(spks,1),1)];
                    POS = [POS;posss];
                end
            end

            RUN2 = []; SPIKE2 = []; cid2 = [];gid2 =[]; POS2 = [];
            for o = 1:length(onset2)
                if onset2(o)+2000<length(runnow) && onset2(o)-2000>1
                    R = runnow(onset2(o)-2000:onset2(o)+2000); %5sec
                    R = resample(R,length(edges)-1,length(R));
                    spks = [];
                    for u = 1:length(unts)
                        cucnt2 = cucnt2+1;
                        cid2 = [cid2;cucnt2];
                        gid2 = [gid2;gtypenow];
                        data = allDATA{unts(u)};
                        tmp = find(data>=onset2(o)/SFnt*SFglx-150000);%-5sec
                        tmp2 = find(data(tmp)<=onset2(o)/SFnt*SFglx+150000);
                        data = data(tmp(tmp2))-onset2(o)/SFnt*SFglx+150000+1;
                        fr = histcounts(data,edges);
                        bck = mean(fr(1:2/binSizeN));
                        st = std(fr(1:2/binSizeN));
                        fr = (fr-bck)./st;
                        tmp = find(fr==Inf); fr(tmp) = NaN;
                        spks = [spks;fr];
                    end
                    cucnt2 = ucnt;
                    SPIKE2 = [SPIKE2;spks];
                    RUN2 = [RUN2;repmat(R,size(spks,1),1)];
                    POS2 = [POS2;posss];
                end
            end

            if s == 1
                allSPIKE3 = [allSPIKE3;SPIKE]; allRUN3 = [allRUN3;RUN];
                cellID3 = [cellID3;cid];  cellID3n = [cellID3n;cid2];
                allnSPIKE3 = [allnSPIKE3;SPIKE2]; allnRUN3 = [allnRUN3;RUN2];
                cellID3g = [cellID3g;gid];cellID3ng = [cellID3ng;gid2];
                allPos = [allPos;POS]; allPosn = [allPosn;POS2];
            else
                allSPIKE0 = [allSPIKE0;SPIKE]; allRUN0 = [allRUN0;RUN];
                cellID0 = [cellID0;cid]; cellID0n = [cellID0n;cid2];
                allnSPIKE0 = [allnSPIKE0;SPIKE2]; allnRUN0 = [allnRUN0;RUN2];
                cellID0g = [cellID0g;gid]; cellID0ng = [cellID0ng;gid2];
            end
            % subplot(2,8,i+(s-1)*8)
            % % imagesc(SPIKE)
            % plot(nanmean(SPIKE))
            % hold on
            % plot(mean(RUN)/500)
            % title([int2str(length(rid)),' runs / ',int2str(size(spks,1)),' cells'])
        end
    end
    ucnt = ucnt + length(unts);
end

%% ... continuation
thrsh = 1;


SPIKE0 = [];
SPIKE3 = [];
RUN0 = [];
RUN3 = [];
nSPIKE0 = [];
nSPIKE3 = [];
nRUN0 = [];
nRUN3 = [];



uid3 = unique(cellID3);
gid3 = []; ngid3 = [];
for u = 1:length(uid3)
    tmp = find(cellID3==uid3(u));
    if u == 1
        disp([int2str(length(tmp)),' unique runs'])
    end
    gid3 = [gid3; cellID3g(tmp(1))];
    data = allSPIKE3(tmp,:);
    M = nanmean(data,1);
    SPIKE3 = [SPIKE3;M];
    RUN3 = [RUN3;nanmean(allRUN3(tmp,:),1)];
    tmp = find(cellID3n==uid3(u));
    ngid3 = [ngid3; cellID3ng(tmp(1))];
    data = allnSPIKE3(tmp,:);
    M = nanmean(data,1);
    nSPIKE3 = [nSPIKE3;M];
    nRUN3 = [nRUN3;nanmean(allnRUN3(tmp,:),1)];
end


if areatodo == 1
    tit = 'Pbg';
elseif areatodo == 2
    tit = 'dSC';
elseif areatodo == 6
    tit = 'PAGl';
end

%plot for ND3 and ND0
for ndx = 0

    if ndx == 0
        [s33,~] = max(SPIKE3(gid3==0,40:50)');%running starts at 5/binSizeN, we want 500ms before + bin of running
        [s00,~] = max(SPIKE3(gid3==1,40:50)');
        [r33,~] = max(RUN3(gid3==0,50:end)');
        [r00,~] = max(RUN3(gid3==1,50:end)');
        [ns33,~] = max(nSPIKE3(ngid3==0,40:50)');%running starts at 5/binSizeN, we want 500ms before + bin of running
        [ns00,~] = max(nSPIKE3(ngid3==1,40:50)');
        [nr33,~] = max(nRUN3(ngid3==0,50:end)');
        [nr00,~] = max(nRUN3(ngid3==1,50:end)');
        SPIKE = SPIKE3;nSPIKE = nSPIKE3;
        gid = gid3;ngid = ngid3;
        allRUN = allRUN3;allnRUN = allnRUN3;

    else
        [s33,~] = max(SPIKE0(gid0==0,40:50)');%running starts at 5/binSizeN, we want 500ms before + bin of running
        [s00,~] = max(SPIKE0(gid0==1,40:50)');
        [r33,~] = max(RUN0(gid0==0,50:end)');
        [r00,~] = max(RUN0(gid0==1,50:end)');
        [ns33,~] = max(nSPIKE0(ngid0==0,40:50)');%running starts at 5/binSizeN, we want 500ms before + bin of running
        [ns00,~] = max(nSPIKE0(ngid0==1,40:50)');
        [nr33,~] = max(nRUN0(ngid0==0,50:end)');
        [nr00,~] = max(nRUN0(ngid0==1,50:end)');
        SPIKE = SPIKE0;nSPIKE = nSPIKE0;
        gid = gid0; ngid = ngid0;
        allRUN = allRUN0;allnRUN = allnRUN0;


    end

    figure
    % subplot(3,4,1)
    % scatter(s00,s33,5,'k') %x-axis KO, y-axis WT
    % hold on
    % plot([0 3],[0 3],'-b')
    % % plot([1 1],[0 3],'--b')
    % % plot([0 3],[1 1],'--b')
    % tmp = find(~isnan(s00));
    % tmp2 = find(~isnan(s33(tmp)));
    % tmp = tmp(tmp2);
    % P = polyfit(s00(tmp),s33(tmp),1);
    % yfit = P(1)*s00(tmp)+P(2);
    % hold on;
    % % plot(s00(tmp),yfit,'r-.');
    %
    % axis([0 3 0 3])
    % xlabel('peak pre-running z-score ND0')
    % ylabel('peak pre-running z-score ND3')

    % subplot(3,4,5)
    % D =  s33(tmp)-s00(tmp);
    % N = find(D<0);
    % histogram(D)
    % title(['median diff. ND3-ND0: ',num2str(round(median(D)*100)/100),'; ',int2str(100/length(tmp)*length(N)),' % cells with ND3<ND0'])

    subplot(3,4,4)
    data = smooth(nanmean(SPIKE(gid==1,:)),5);% blue is
    plot(data,'-k')
    hold on
    data = smooth(nanmean(SPIKE(gid==0,:)),5);
    ylim = get(gca,'ylim');
    plot([50 50],[ylim(1) ylim(2)],'--k')
    plot(data,'-r')
    ylabel('mean z-score')
    title('spont. running event aligned')

    data = smooth(nanmean(nSPIKE(ngid==1,:)),5);
    plot(data,'--k')
    data = smooth(nanmean(nSPIKE(ngid==0,:)),5);
    plot(data,'--r')
    legend('WY','','KO','WT_noevent','KO_noevent','interpreter','none')

    subplot(3,4,1)
    SP = SPIKE(gid==1,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    % RN = allRUN(gid==1,:);
    %       cof = [];
    %       for x = 1:size(SP,1)
    %       co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
    % cof = [cof;co];
    %       end
    %       tmp = find(cof>thrsh);
    % tmp = find(s00>thrsh);
    SP = SPIKE(gid==1,:);
    data = smooth(nanmean(SP(tmp,:)),5);% blue is
    plot(data,'-k')
    hold on
    SP = SPIKE(gid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    %        RN = allRUN(gid==0,:);
    %       cof = [];
    %       for x = 1:size(SP,1)
    %       co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
    % cof = [cof;co];
    %       end
    % tmp = find(cof>thrsh);
    % tmp = find(s33>thrsh);
    SP = SPIKE(gid==0,:);
    data = smooth(nanmean(SP(tmp,:)),5);% blue is
    ylim = get(gca,'ylim');
    plot([50 50],[ylim(1) ylim(2)],'--k')
    plot(data,'-r')
    ylabel('mean z-score')
    title('spont. running event aligned')

    SP = SPIKE(ngid==1,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    % tmp = find(ns00>thrsh);
    SP = nSPIKE(ngid==1,:);
    data = smooth(nanmean(SP(tmp,:)),5);% blue is
    plot(data,'--k')
    SP = SPIKE(ngid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    % tmp = find(ns33>thrsh);
    SP = nSPIKE(ngid==0,:);
    data = smooth(nanmean(SP(tmp,:)),5);% blue is
    plot(data,'--r')
    legend('WT','','KO','WT_noevent','KO_noevent','interpreter','none')


    subplot(3,4,6)
    % tmp = find(s00>thrsh);

    hold on
    % tmp = find(s33>thrsh);
    SP = SPIKE(gid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    h = histcounts(s33(tmp),0:0.5:5);
    c = cdfplot(s33(tmp));
    set(c,'color','r')
    % plot(0.25:0.5:4.75,h./sum(h),'-r')

    SP = SPIKE(ngid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    h = histcounts(ns33(tmp),0:0.5:5);
    % plot(0.25:0.5:4.75,h./sum(h),'--r')
    c = cdfplot(ns33(tmp));
    set(c,'color','r','linestyle','--')
    xlabel('peak pre-running z-score')
    ylabel('%cells')

    subplot(3,4,2)
    % tmp = find(s33>thrsh);
    SP = SPIKE(gid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    [x1,x2] = sort(s33(tmp),'descend');
    SP = SP(tmp,:);
    imagesc(SP(x2,:),[-0.5 2])
    colmapnew = cmocean('balance',120,'pivot',0);
    colormap(gca,colmapnew)
    hold on
    plot([50 50],[0.5 length(s33)+0.5],'-r')
    title([tit,' - KO'])



    subplot(3,4,9)
    [x1,x2] = sort(ns33,'descend');
    SP = nSPIKE(ngid==0,:);
    imagesc(SP(x2,:),[-0.5 2])
    colmapnew = cmocean('balance',120,'pivot',0);
    colormap(gca,colmapnew)
    hold on
    plot([50 50],[0.5 length(s33)+0.5],'-r')
    title([tit,' - KO-norun'])

    % subplot(3,4,10)
    % [x1,x2] = sort(ns00,'descend');
    % SP = nSPIKE(ngid==1,:);
    % imagesc(SP(x2,:),[-0.5 2])
    % colmapnew = cmocean('balance',120,'pivot',0);
    % colormap(gca,colmapnew)
    % hold on
    % plot([50 50],[0.5 length(s00)+0.5],'-k')
    % title([tit,' - WT-norun'])

    subplot(3,4,7)
    ur0 = unique(allRUN(gid==1,:),'rows');
    ur3 = unique(allRUN(gid==0,:),'rows');
    plot(nanmean(ur0,1),'-k')
    hold on
    plot(nanmean(ur3,1),'-r')
    title('mean running speed')

    subplot(3,4,11)
    ur0 = unique(allnRUN(ngid==1,:),'rows');
    ur3 = unique(allnRUN(ngid==0,:),'rows');
    plot(nanmean(ur0,1),'-k')
    hold on
    plot(nanmean(ur3,1),'-r')
    title('mean running speed')

    %max speed before running / max. running speed
    subplot(3,4,8)

    %  SP = SPIKE(gid==1,:);
    %   S = sum(SP(:,50:60),2);
    %   tmp = find(S>thrsh);
    % h = histcounts(s00(tmp)./r00(tmp),-0.01:0.002:0.09);
    % c = cdfplot(s00(tmp)./r00(tmp));
    % set(c,'color','k')
    % plot(-0.0090:0.002:0.09,h./sum(h),'-k')
    hold on
    % tmp = find(s33>thrsh);
    SP = SPIKE(gid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    h = histcounts(s33(tmp)./r33(tmp),-0.01:0.002:0.09);
    c = cdfplot(s33(tmp)./r33(tmp));
    set(c,'color','r')
    % plot(-0.0090:0.002:0.09,h./sum(h),'-r')
    % tmp = find(ns00>thrsh);
    % h = histcounts(ns00(tmp)./nr00(tmp),-0.01:0.002:0.09);
    % plot(-0.0090:0.002:0.09,h./sum(h),'--k')
    %       tmp = find(ns33>thrsh);
    % h = histcounts(ns33(tmp)./nr33(tmp),-0.01:0.002:0.09);
    % plot(-0.0090:0.002:0.09,h./sum(h),'--r')
    xlabel('pre neural activity / running')

    subplot(3,4,12)
    % SP = SPIKE(gid==1,:);
    % S = sum(SP(:,50:60),2);
    %  tmp = find(S>thrsh);
    %    S = sum(SP(tmp,40:50),2);
    % c = cdfplot(S);
    % set(c,'color','k')
    hold on
    SP = SPIKE(gid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    S = sum(SP(tmp,40:50),2);
    c = cdfplot(S);
    set(c,'color','r')
    % SP = nSPIKE(ngid==1,:);
    %   S = sum(SP(:,50:60),2);
    %  tmp = find(S>thrsh);
    %    S = sum(SP(tmp,40:50),2);
    % c = cdfplot(S);
    % set(c,'color','k','linestyle','--')
    SP = nSPIKE(ngid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    S = sum(SP(tmp,40:50),2);
    c = cdfplot(S);
    set(c,'color','r','linestyle','--')
    title('AUC 1sec pre-run')

    subplot(3,4,5)
    % SP = SPIKE(gid==1,:);
    % S = sum(SP(:,50:60),2);
    % tmp = find(S>thrsh);
    % SP = SP(tmp,:);
    % RN = allRUN(gid==1,:);
    % RN = RN(tmp,:);
    % cof = [];
    % for x = 1:size(SP,1)
    %     co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
    %     cof = [cof;co];
    % end
    % c = cdfplot(cof);
    % set(c,'color','k')
    hold on
    SP = SPIKE(gid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    SP = SP(tmp,:);
    RN = allRUN(gid==0,:);
    RN = RN(tmp,:);
    cof = [];
    for x = 1:size(SP,1)
        co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
        cof = [cof;co];
    end
    c = cdfplot(cof);
    set(c,'color','r')

    %  SP = nSPIKE(ngid==1,:);
    % S = sum(SP(:,50:60),2);
    % tmp = find(S>thrsh);
    % SP = SP(tmp,:);
    % RN = allnRUN(ngid==1,:);
    % RN = RN(tmp,:);
    % cof = [];
    % for x = 1:size(SP,1)
    %     co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
    %     cof = [cof;co];
    % end
    % c = cdfplot(cof);
    % set(c,'color','k','linestyle','--')

    SP = nSPIKE(ngid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    SP = SP(tmp,:);
    RN = allnRUN(ngid==0,:);
    RN = RN(tmp,:);
    cof = [];
    for x = 1:size(SP,1)
        co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
        cof = [cof;co];
    end
    c = cdfplot(cof);
    set(c,'color','r','linestyle','--')
    xlabel('correlation neural activit vs. running trace')
end
%% ... continuation alternative (not averaging per cell)
thrsh = 1;
saveit = 1;

arnms = {'PBG','bic','POST','dhc','VIS','ll'};

SPIKE0 = [];
SPIKE3 = [];
RUN0 = [];
RUN3 = [];
nSPIKE0 = [];
nSPIKE3 = [];
nRUN0 = [];
nRUN3 = [];
POS3 = [];
nPOS3 = [];

dosort = 0;

uid3 = unique(cellID3);
gid3 = []; ngid3 = [];
for u = 1:length(uid3)
    tmp = find(cellID3==uid3(u));
    if u == 1
        disp([int2str(length(tmp)),' unique runs'])
        nuniquerun = length(tmp);
    end
    gid3 = [gid3; cellID3g(tmp)];
    data = allSPIKE3(tmp,:);
    M = nanmean(data,1);
    SPIKE3 = [SPIKE3;data];
    RUN3 = [RUN3;allRUN3(tmp,:)];
    POS3 = [POS3;allPos(tmp,:)];
    tmp = find(cellID3n==uid3(u));
    ngid3 = [ngid3; cellID3ng(tmp)];
    data = allnSPIKE3(tmp,:);
    M = nanmean(data,1);
    nSPIKE3 = [nSPIKE3;data];
    nRUN3 = [nRUN3;allnRUN3(tmp,:)];
    nPOS3 = [nPOS3;allPosn(tmp,:)];
end


if areatodo == 1
    tit = 'Pbg';
elseif areatodo == 2
    tit = 'bic';
elseif areatodo == 3
    tit = 'POST';
elseif areatodo == 4
    tit = 'dhc';
elseif areatodo == 5
    tit = 'VIS';
else
    tit = 'laminar lem';
end

%plot for ND3 and ND0
for ndx = 0

    if ndx == 0
        [s33,~] = max(SPIKE3(gid3==0,40:50)');%running starts at 5/binSizeN, we want 500ms before + bin of running
        [s00,~] = max(SPIKE3(gid3==1,40:50)');
        [r33,~] = max(RUN3(gid3==0,50:end)');
        [r00,~] = max(RUN3(gid3==1,50:end)');
        [ns33,~] = max(nSPIKE3(ngid3==0,40:50)');%running starts at 5/binSizeN, we want 500ms before + bin of running
        [ns00,~] = max(nSPIKE3(ngid3==1,40:50)');
        [nr33,~] = max(nRUN3(ngid3==0,50:end)');
        [nr00,~] = max(nRUN3(ngid3==1,50:end)');
        SPIKE = SPIKE3;nSPIKE = nSPIKE3;
        gid = gid3;ngid = ngid3;
        allRUN = allRUN3;allnRUN = allnRUN3;

    else
        [s33,~] = max(SPIKE0(gid0==0,40:50)');%running starts at 5/binSizeN, we want 500ms before + bin of running
        [s00,~] = max(SPIKE0(gid0==1,40:50)');
        [r33,~] = max(RUN0(gid0==0,50:end)');
        [r00,~] = max(RUN0(gid0==1,50:end)');
        [ns33,~] = max(nSPIKE0(ngid0==0,40:50)');%running starts at 5/binSizeN, we want 500ms before + bin of running
        [ns00,~] = max(nSPIKE0(ngid0==1,40:50)');
        [nr33,~] = max(nRUN0(ngid0==0,50:end)');
        [nr00,~] = max(nRUN0(ngid0==1,50:end)');
        SPIKE = SPIKE0;nSPIKE = nSPIKE0;
        gid = gid0; ngid = ngid0;
        allRUN = allRUN0;allnRUN = allnRUN0;


    end

    figure('position',[1 913 1920 956.8000])
    set(0,'DefaultAxesFontName','Arial')


    % subplot(3,4,1)
    % scatter(s00,s33,5,'k') %x-axis KO, y-axis WT
    % hold on
    % plot([0 3],[0 3],'-b')
    % % plot([1 1],[0 3],'--b')
    % % plot([0 3],[1 1],'--b')
    % tmp = find(~isnan(s00));
    % tmp2 = find(~isnan(s33(tmp)));
    % tmp = tmp(tmp2);
    % P = polyfit(s00(tmp),s33(tmp),1);
    % yfit = P(1)*s00(tmp)+P(2);
    % hold on;
    % % plot(s00(tmp),yfit,'r-.');
    %
    % axis([0 3 0 3])
    % xlabel('peak pre-running z-score ND0')
    % ylabel('peak pre-running z-score ND3')

    % subplot(3,4,5)
    % D =  s33(tmp)-s00(tmp);
    % N = find(D<0);
    % histogram(D)
    % title(['median diff. ND3-ND0: ',num2str(round(median(D)*100)/100),'; ',int2str(100/length(tmp)*length(N)),' % cells with ND3<ND0'])

    subplot(3,4,4)
    data = smooth(nanmean(SPIKE(gid==1,:)),5);% blue is
    plot(data,'-k')
    hold on
    data = smooth(nanmean(SPIKE(gid==0,:)),5);
    ylim = get(gca,'ylim');
    plot([50 50],[ylim(1) ylim(2)],'--k')
    plot(data,'-r')
    ylabel('mean z-score')
    title('spont. running aligned, >thrsh only')

    data = smooth(nanmean(nSPIKE(ngid==1,:)),5);
    plot(data,'--k')
    data = smooth(nanmean(nSPIKE(ngid==0,:)),5);
    plot(data,'--r')
    legend('WY','','KO','WT_noevent','KO_noevent','interpreter','none')

    subplot(3,4,1)
    SP = SPIKE(gid==1,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    % RN = allRUN(gid==1,:);
    %       cof = [];
    %       for x = 1:size(SP,1)
    %       co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
    % cof = [cof;co];
    %       end
    %       tmp = find(cof>thrsh);
    % tmp = find(s00>thrsh);
    SP = SPIKE(gid==1,:);
    data = smooth(nanmean(SP(tmp,:)),5);% blue is
    plot(data,'-k')
    hold on
    SP = SPIKE(gid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    %        RN = allRUN(gid==0,:);
    %       cof = [];
    %       for x = 1:size(SP,1)
    %       co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
    % cof = [cof;co];
    %       end
    % tmp = find(cof>thrsh);
    % tmp = find(s33>thrsh);
    SP = SPIKE(gid==0,:);
    data = smooth(nanmean(SP(tmp,:)),5);% blue is
    ylim = get(gca,'ylim');
    plot([50 50],[ylim(1) ylim(2)],'--k')
    plot(data,'-r')
    ylabel('mean z-score')
    title('spont. running aligned, all')

    SP = SPIKE(ngid==1,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    % tmp = find(ns00>thrsh);
    SP = nSPIKE(ngid==1,:);
    data = smooth(nanmean(SP(tmp,:)),5);% blue is
    plot(data,'--k')
    SP = SPIKE(ngid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    % tmp = find(ns33>thrsh);
    SP = nSPIKE(ngid==0,:);
    data = smooth(nanmean(SP(tmp,:)),5);% blue is
    plot(data,'--r')
    legend('WT','','KO','WT_noevent','KO_noevent','interpreter','none')


    subplot(3,4,6)
    % tmp = find(s00>thrsh);

    hold on
    % tmp = find(s33>thrsh);
    SP = SPIKE(gid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    h = histcounts(s33(tmp),0:0.5:5);
    c = cdfplot(s33(tmp));
    set(c,'color','r')
    % plot(0.25:0.5:4.75,h./sum(h),'-r')

    SP = SPIKE(ngid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    h = histcounts(ns33(tmp),0:0.5:5);
    % plot(0.25:0.5:4.75,h./sum(h),'--r')
    c = cdfplot(ns33(tmp));
    set(c,'color','r','linestyle','--')
    xlabel('peak pre-running z-score')
    ylabel('%cells')

    subplot(3,4,2)
    % tmp = find(s33>thrsh);
    SP = SPIKE(gid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    if dosort == 1
        [x1,x2] = sort(s33(tmp),'descend');
    else
        x2 = length(tmp):-1:1;
    end
    SP = SP(tmp,:);
    imagesc(SP(x2,:),[-0.5 2])
    colmapnew = cmocean('balance',120,'pivot',0);
    colormap(gca,flipud(gray))
    hold on
    plot([50 50],[0.5 length(s33)+0.5],'-r')
    title([tit,' - KO'])



    subplot(3,4,9)
    % [x1,x2] = sort(ns33,'descend');
    SP = nSPIKE(ngid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    if dosort == 1
        [x1,x2] = sort(s33(tmp),'descend');
    else
        x2 = length(tmp):-1:1;
    end
    SP = SP(tmp,:);
    imagesc(SP(x2,:),[-0.5 2])
    colmapnew = cmocean('balance',120,'pivot',0);
    colormap(gca,flipud(gray))
    hold on
    plot([50 50],[0.5 length(s33)+0.5],'-r')
    title([tit,' - KO-norun'])

    % subplot(3,4,10)
    % [x1,x2] = sort(ns00,'descend');
    % SP = nSPIKE(ngid==1,:);
    % imagesc(SP(x2,:),[-0.5 2])
    % colmapnew = cmocean('balance',120,'pivot',0);
    % colormap(gca,colmapnew)
    % hold on
    % plot([50 50],[0.5 length(s00)+0.5],'-k')
    % title([tit,' - WT-norun'])

    subplot(3,4,7)
    ur0 = unique(allRUN(gid==1,:),'rows');
    ur3 = unique(allRUN(gid==0,:),'rows');
    plot(nanmean(ur0,1),'-k')
    hold on
    plot(nanmean(ur3,1),'-r')
    title(['mean running speed, n = ',num2str(nuniquerun)])

    subplot(3,4,11)
    ur0 = unique(allnRUN(ngid==1,:),'rows');
    ur3 = unique(allnRUN(ngid==0,:),'rows');
    plot(nanmean(ur0,1),'-k')
    hold on
    plot(nanmean(ur3,1),'-r')
    title('mean running speed')

    %max speed before running / max. running speed
    subplot(3,4,8)

    %  SP = SPIKE(gid==1,:);
    %   S = sum(SP(:,50:60),2);
    %   tmp = find(S>thrsh);
    % h = histcounts(s00(tmp)./r00(tmp),-0.01:0.002:0.09);
    % c = cdfplot(s00(tmp)./r00(tmp));
    % set(c,'color','k')
    % plot(-0.0090:0.002:0.09,h./sum(h),'-k')
    hold on
    % tmp = find(s33>thrsh);
    SP = SPIKE(gid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    h = histcounts(s33(tmp)./r33(tmp),-0.01:0.002:0.09);
    c = cdfplot(s33(tmp)./r33(tmp));
    set(c,'color','r')
    % plot(-0.0090:0.002:0.09,h./sum(h),'-r')
    % tmp = find(ns00>thrsh);
    % h = histcounts(ns00(tmp)./nr00(tmp),-0.01:0.002:0.09);
    % plot(-0.0090:0.002:0.09,h./sum(h),'--k')
    %       tmp = find(ns33>thrsh);
    % h = histcounts(ns33(tmp)./nr33(tmp),-0.01:0.002:0.09);
    % plot(-0.0090:0.002:0.09,h./sum(h),'--r')
    xlabel('pre neural activity / running')

    subplot(3,4,12)
    % SP = SPIKE(gid==1,:);
    % S = sum(SP(:,50:60),2);
    %  tmp = find(S>thrsh);
    %    S = sum(SP(tmp,40:50),2);
    % c = cdfplot(S);
    % set(c,'color','k')
    hold on
    SP = SPIKE(gid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    S = sum(SP(tmp,40:50),2);
    c = cdfplot(S);
    set(c,'color','r')
    % SP = nSPIKE(ngid==1,:);
    %   S = sum(SP(:,50:60),2);
    %  tmp = find(S>thrsh);
    %    S = sum(SP(tmp,40:50),2);
    % c = cdfplot(S);
    % set(c,'color','k','linestyle','--')
    SP = nSPIKE(ngid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    S = sum(SP(tmp,40:50),2);
    c = cdfplot(S);
    set(c,'color','r','linestyle','--')
    title('AUC 1sec pre-run')

    subplot(3,4,5)
    % SP = SPIKE(gid==1,:);
    % S = sum(SP(:,50:60),2);
    % tmp = find(S>thrsh);
    % SP = SP(tmp,:);
    % RN = allRUN(gid==1,:);
    % RN = RN(tmp,:);
    % cof = [];
    % for x = 1:size(SP,1)
    %     co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
    %     cof = [cof;co];
    % end
    % c = cdfplot(cof);
    % set(c,'color','k')
    hold on
    SP = SPIKE(gid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    SP = SP(tmp,:);
    RN = allRUN(gid==0,:);
    RN = RN(tmp,:);
    cof = [];
    for x = 1:size(SP,1)
        co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
        cof = [cof;co];
    end
    c = cdfplot(cof);
    set(c,'color','r')

    %  SP = nSPIKE(ngid==1,:);
    % S = sum(SP(:,50:60),2);
    % tmp = find(S>thrsh);
    % SP = SP(tmp,:);
    % RN = allnRUN(ngid==1,:);
    % RN = RN(tmp,:);
    % cof = [];
    % for x = 1:size(SP,1)
    %     co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
    %     cof = [cof;co];
    % end
    % c = cdfplot(cof);
    % set(c,'color','k','linestyle','--')

    SP = nSPIKE(ngid==0,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    SP = SP(tmp,:);
    RN = allnRUN(ngid==0,:);
    RN = RN(tmp,:);
    cof = [];
    for x = 1:size(SP,1)
        co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
        cof = [cof;co];
    end
    c = cdfplot(cof);
    set(c,'color','r','linestyle','--')
    xlabel('correlation neural activit vs. running trace')
end
set(findobj(gcf, 'Type', 'axes'), 'TickDir', 'out');
if saveit == 1
    saveas(gcf,fullfile(pSave,['spontrunning_respondingCells_',arnms{areatodo},'_threshold',int2str(thrsh),'.svg']))
end