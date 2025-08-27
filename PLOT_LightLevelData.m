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
pProject = 'N:\Projects\Melanopsin';

addpath(genpath(pHelper))
load(fullfile(pData,'List_Neuropixels_singleCells'))


SFglx = 30000; %estimated sampling frequency spikeGlx
SFnt = 400; % estimated neurotar sampling frequency

stimulusLookUp = [31	32	33	34	35	315	316	36	37	38	39	310	311	312,...,
    313	314	317	318	319	320	41	42	43	44	45	415	416	46	47	48	49	410,...,
    411	412	413	414	417	418	419	420];%stimulus IDs
stimulusLookUpNames = {'looming',	'sweeping',	'whiteloom',	'dimm',	'cricket',...,
    'whiteflash',	'chirp'	'DG_T-N',	'DG_TTS-NNI',	'DG_TSS-NII',	'DG_S-I',...,
    'DG_NSS-TII',	'DG_NNS-TTI',	'DG_N-T',	'DG_NNI-TTS',	'DG_NII-TSS',...,
    'sparsenoise',	'DG_I-S',	'DG_TTI-NNS',	'DG_TII-NSS',	'looming_r',...,
    'sweeping_r',	'whiteloom_r',	'dimm_r',	'cricket_r',	'whiteflash_r',...,
    'chirp_r',	'DG_T-N_r',	'DG_TTS-NNI_r',	'DG_TSS-NII_r',	'DG_S-I_r',...,
    'DG_NSS-TII_r',	'DG_NNS-TTI_r',	'DG_N-T_r',	'DG_NNI-TTS_r',	'DG_NII-TSS_r',...,
    'sparsenoise_r',	'DG_I-S_r',	'DG_TTI-NNS_r',	'DG_TII-NSS_r'};

warning off
%% extract info
colInfo = {'exp#','date','strain','area (general)','sex','age',...,
    'optogenetics','optogenetics area','chemogenetics','siRNA','neuron specific brain areas','quality','ypos'};

clc
for c = 1:12%length(colInfo)
    now = List_Neuropixels_singleCells(:,c+1);
    if ~ischar(now{1})
        now = cell2mat(now);
    end
    curr = unique(now);
    disp(' ')
    disp(['for column ',int2str(c+1),' "',colInfo{c},'", the following choices are available:'])
    disp(curr)
end
%% add what data to extract
columns2check = [4];%[2]
info2check = {'ZH3_ko'};%{'000072'} to choose all data from experiment 72
columns2check2 = [13];%quality
info2check2 = {2};
excludit = {};%excludit = {'20240925b'};

loaddataset = 1;
datasetname = 'dataset_20250306_KO.mat';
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
    temp = [];
    for c = 1:length(columns2check2)
        if ischar(List_Neuropixels_singleCells{1,columns2check2(c)})
            incl = ismember(List_Neuropixels_singleCells(:,columns2check2(c)),info2check2{c});
            temp = [temp;find(incl)];
        else
            incl = find(cell2mat(List_Neuropixels_singleCells(:,columns2check2(c)))==info2check2{c});
            temp = [temp;incl];
        end
    end
    totake = intersect(temp,totake);

    temp = [];
    for c = 1:length(excludit)
        excl = ismember(List_Neuropixels_singleCells(:,3),excludit{c});
        temp = [temp;find(excl)];
    end
    totake = setdiff(totake,temp);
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
        if ~isempty(regexp(brainarea{b},'SCs'))
            brainarea2 = [brainarea2;1];
        elseif ~isempty(regexp(brainarea{b},'SCm'))
            brainarea2 = [brainarea2;2];
        elseif  ~isempty(regexp(brainarea{b},'PAGd'))
            brainarea2 = [brainarea2;3];
        elseif  ~isempty(regexp(brainarea{b},'RSPgc'))
            brainarea2 = [brainarea2;4];
        elseif  ~isempty(regexp(brainarea{b},'RSPo'))
            brainarea2 = [brainarea2;5];
        elseif  ~isempty(regexp(brainarea{b},'PAGl'))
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
        if ~isempty(regexp(genotype{b},'ko'))
            genotype2 = [genotype2;0];
        elseif ~isempty(regexp(genotype{b},'wt'))
            genotype2 = [genotype2;1];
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
area1 = 6; a1 = 'PAG';
area2 = 4; a2 = 'cortex';

binSizeN = 0.02; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
D = 30000*60*5; % 10min
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];


collsSC_ND3 = zeros(length(find(brainarea2==1)),length(edges)-1);
colldSC_ND3 = zeros(length(find(brainarea2==2)),length(edges)-1);
collsSC_ND0 = zeros(length(find(brainarea2==1)),length(edges)-1);
colldSC_ND0 = zeros(length(find(brainarea2==2)),length(edges)-1);
SpS_sSC3 = zeros(length(find(brainarea2==1)),1);
SpS_dSC3 = zeros(length(find(brainarea2==2)),1);
SpS_sSC0 = zeros(length(find(brainarea2==1)),1);
SpS_dSC0 = zeros(length(find(brainarea2==2)),1);
cnt = 0;cnt2 = 0;
for d = 1:length(allDATA)

    eid = experimentID(d);
    StimOnset_spikes = expInfo{eid,3};
    ND0start = round(StimOnset_spikes{2}(1)-5*60*30000);%10min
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
        times = allDATA{d};
        tmp = find(times>=ND0start);
        times = times(tmp);
        times = times - ND0start + 1;
        tmp = find(times<D);
        times = times(tmp);
        fr = histcounts(times,edges);
        collsSC_ND0(cnt,:) = fr;
        SpS_sSC0(cnt) = length(times);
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
        times = allDATA{d};
        tmp = find(times>=ND0start);
        times = times(tmp);
        times = times - ND0start + 1;
        tmp = find(times<D);
        times = times(tmp);
        fr = histcounts(times,edges);
        colldSC_ND0(cnt2,:) = fr;
        SpS_dSC0(cnt2) = length(times);
    end
end

figure

ttls = {'ND3_sSC','ND3_dSC','ND0_sSC','ND0_dSC'};

cnt = 0;
for nd = 1:2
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
SpS_dSC0 = SpS_dSC0(find(SpS_dSC0>0));
SpS_sSC3 = SpS_sSC3(find(SpS_sSC3>0));
SpS_sSC0 = SpS_sSC0(find(SpS_sSC0>0));

hs3 = histcounts(SpS_sSC3./600,0:0.5:15);%per sec
hs0 = histcounts(SpS_sSC0./600,0:0.5:15);%per sec
hd3 = histcounts(SpS_dSC3./600,0:0.5:15);%per sec
hd0 = histcounts(SpS_dSC0./600,0:0.5:15);%per sec
plot(hs3./sum(hs3),'-k')
hold on
plot(hs0./sum(hs0),'-c')
plot(hd3./sum(hd3),'--k')
plot(hd0./sum(hd0),'--c')
xlabel('spikes/sec')
ylabel('%cells')
legend([a1,'_ND3'],[a1,'_ND0'],[a2,'_ND3'],[a2,'_ND0'],'interpreter','none')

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
D = 30000*5; % 30
prestim = 30000;
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];
D2 = 30000*12;
edges2 = [1:steps:D2+1];

stimone = 31;goodthr = 2;
stimtwo = 36;
areaname = {'SCs','SCm','PAG','RSP'};
doZ = 1; mxfrng = 8;%4

ALL_ND3 = []; ALL_ND0 = [];acnt = 0;
for aa = [2 3 7 ]%5
    acnt = acnt+1;
    LOOM = []; CHIRP = []; LOOM2 = [];
    for d = 1:length(allDATA)
        eid = experimentID(d);
        if brainarea2(d)<aa && brainarea2(d)>aa-2 %1=sSC, 2 = dSC, 3 = PAG, 4 = cortex
            curr = allDATA{d};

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
                end
            end
            for s = 2%ND0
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
                    LOOM2 = [LOOM2;fr];
                end
            end
            for s = 3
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
                    CHIRP = [CHIRP;fr];
                end

            end


        end
    end

    figure

    col = [0 0 0;73 156 200];col = col./255;
    for nd = 1:2
        subplot(2,3,nd)
        if nd == 1%nd3
            data = LOOM;
            ll = 'dim';
        else %nd0
            data = LOOM2;
            ll = 'bright';
        end


        good = find(~isnan(data(:,1)));
        mx = max(data(good,1/binSizeN:2/binSizeN),[],2);
        good2 = find(mx>goodthr);
        good = good(good2);
        [s1,s2] = sort(mx(good2),'descend');
        if doZ == 1
            imagesc(data(good(s2),:),[0 5])
        else
            imagesc(data(good(s2),:),[0 10])
        end
        colmapnew = cmocean('balance',120,'pivot',0);
        colormap(gca,flipud(gray))
        set(gca,'plotboxaspectratio',[1 1/300*length(good) 1])
        hold on
        plot([1/binSizeN 1/binSizeN],[0.5 length(good)+0.5],'-m')
        plot([2/binSizeN 2/binSizeN],[0.5 length(good)+0.5],'-m')
        axis off
        title([areaname{acnt},' - ',ll,' - ',int2str(length(good)),' cells'])

        subplot(2,3,3)
        plot(mean(data(good,:)),'-','color',col(nd,:))
        hold on
        if doZ == 1
            plot([1/binSizeN 1/binSizeN],[0 mxfrng],'-m')
            plot([2/binSizeN 2/binSizeN],[0 mxfrng],'-m')
            axis([0 size(data,2) 0 mxfrng])
        else
            plot([1/binSizeN 1/binSizeN],[0 50],'-m')
            plot([2/binSizeN 2/binSizeN],[0 50],'-m')
            axis([0 size(data,2) 0 50])
        end
        set(gca,'xtick',[1/binSizeN:1/binSizeN:size(data,2)],'xticklabel',[1:size(data,2)*binSizeN])
        xlabel('time (sec)')
        if doZ == 1
            ylabel('mean neural activity (z-score)')
        else
            ylabel('mean firing rate (spks/sec)')
        end

        if nd == 1
            ALL_ND3 = [ALL_ND3;data(good(s2),:)];
        else
            ALL_ND0 = [ALL_ND0;data(good(s2),:)];
        end

        if nd == 2
            subplot(2,3,nd+3)
            data = CHIRP;
            preda = data(:,1:1/binSizeN-1);
            bck = mean(preda,2);
            st = std(preda,[],2);

            good = find(~isnan(data(:,1)));
            mx = max(data(good,1/binSizeN:2/binSizeN),[],2);
            good2 = find(mx>goodthr);
            good = good(good2);
            imagesc(data(good,:),[0 10])
            set(gca,'plotboxaspectratio',[1 1/300*length(good) 1])

            colmapnew = cmocean('balance',120,'pivot',0);
            colormap(gca,flipud(gray))
            subplot(2,3,6)
            plot(mean(data(good,:)),'-','color',col(nd,:))
            hold on
        end
    end


    figure
    %latency, peak, #responding units
    linest = {'-','--'};
    for nd = 1:2

        if nd == 1%nd3
            data = LOOM;
        else %nd0
            data = LOOM2;
        end
        preda = data(:,1:1/binSizeN-1);
        bck = mean(preda,2);
        st = std(preda,[],2);
        good = find(~isnan(data(:,1)));
        mx = max(data(good,1/binSizeN:2/binSizeN),[],2);
        good2 = find(mx>goodthr);
        good = good(good2);
        mx = mx(good2);

        [mx2,lat] = max(data(good,1/binSizeN:1/binSizeN+0.2/binSizeN),[],2);

        subplot(2,2,1) %peak
        % h = histcounts(mx,0:15);
        % plot(0.5:14.5,h/sum(h),linest{nd},'color',col(nd,:))
        c = cdfplot(mx);
        set(c,'color',col(nd,:))
        hold on
        if doZ == 1
            xlabel('max. z-score')
        else
            xlabel('max. firing rate')
        end
        ylabel('fraction of cells')
        title('peaks')

        subplot(2,2,3)%early peaks
        % h = histcounts(mx2,0:15);
        % plot(0.5:14.5,h/sum(h),linest{nd},'color',col(nd,:))
        c = cdfplot(mx2);
        set(c,'color',col(nd,:))
        hold on
        if doZ == 1
            xlabel('max. z-score first 200ms')
        else
            xlabel('max. firing rate first 200ms')
        end
        ylabel('fraction of cells')
        title('early peaks')

        subplot(2,2,4)%latency
        % h = histcounts(lat.*binSizeN.*1000,0:10:250);
        % plot(5:10:245,h/sum(h),linest{nd},'color',col(nd,:))
        c = cdfplot(lat.*binSizeN.*1000);
        set(c,'color',col(nd,:))
        hold on
        title('latency')
        xlabel('latency to peak (ms)')
        ylabel('fraction of cells')

        subplot(2,2,2)
        % plot(nd,100/size(data,1)*length(good2),'o','markerfacecolor',col(nd,:))
        % hold on
        % axis([0 3 0 100])
        % title('fraction responding cells')
        AUC = sum(data(good,1/binSizeN:3/binSizeN),2);
        % h = histcounts(AUC,0:20:300);
        %   plot(10:20:290,h/sum(h),linest{nd},'color',col(nd,:))
        c = cdfplot(AUC);
        set(c,'color',col(nd,:))
        hold on
        title('AUC')

    end

end
figure;subplot(1,2,1)
imagesc(ALL_ND3,[0 10])
colmapnew = cmocean('balance',120,'pivot',0);
colormap(gca,colmapnew)
subplot(1,2,2)
imagesc(ALL_ND0,[0 10])
colmapnew = cmocean('balance',120,'pivot',0);
colormap(gca,colmapnew)


%% ---behavior responses
figure
allSpS = []; allCpS = [];
id = unique(experimentID);
binSizeN = 0.02; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
SFglx = 30000;
steps = binSizeN*SFglx;

for i = 1:length(id)
    running = expInfo{i,8};
    startglx = expInfo{i,3}{1}(1)/SFglx;%in sec
    startntr = expInfo{i,5}{1}(1)/SFnt;%in sec
    firstspike = (startglx-startntr)*SFglx;

    unts = find(experimentID == id(i));
    tmp = find(brainarea2(unts)==1);
    unts = unts(tmp);
    dtexp = date_exp(unts(1),:);
    fl = dir(fullfile(pBase,dtexp(1:6),dtexp(8:end),'NPX','0*'));
    load(fullfile(fl.folder,fl.name,'metaProcessing'))
    load(fullfile(fl.folder,fl.name,'allTriggers'))

    % endND3 = metaProcessing.Endtimes.glx(1).*SFglx-firstspike;
    endND3 = expInfo{i,3}{1}(end)+90000;
    endND0 = metaProcessing.Endtimes.glx(1).*SFglx+metaProcessing.Endtimes.glx(2).*SFglx-firstspike;
    L = [];
    for t = 1:length(allTriggers{1})
        L = [L;length(allTriggers{1}{t})];
    end
    [m1,m2] = max(L);
    tmp = find(allTriggers{1}{m2}<endND0);
    D = diff(allTriggers{1}{m2}(tmp));

    tmp2 = find(D>35000);tmp2 = tmp2(end);
    tmp3 = find(D(tmp2:end)<25000);
    if isempty(tmp3)
        tmp3 = tmp2;
    else
        tmp3 = tmp2+tmp3(end);
    end
    % startND0 = allTriggers{1}{m2}(tmp3);
    startND0 = expInfo{i,3}{2}(1)-60000;

    %ND3 currently from start of Neurotar recording to last stimulus + 3min
    %inbetween currently from last ND3 stimulus + 3min to first ND0 stimulus - 2min
    %ND0 currently from first ND0 stimulus -2min to end of second file

    currSpS = []; currCpS = [];
    for s = 1:3
        if s == 1
            start = firstspike;
            startN = 1;
            stop = endND3;
            stopN = endND3/SFglx.*SFnt;
        elseif s == 2
            start = endND3;
            startN = endND3/SFglx.*SFnt;
            stop = startND0;
            stopN = startND0/SFglx.*SFnt;
        else
            start = startND0;
            startN = startND0/SFglx.*SFnt;
            stop = endND0;
            stopN = endND0/SFglx.*SFnt;
        end
        disp([int2str(s),' - ',num2str((stop-start)/30000)])

        SpS = []; inbetwn = [];
        for u = 1:length(unts)
            data = allDATA{unts(u)};
            tmp = find(data>start);
            tmp2 = find(data(tmp)<stop);
            data = data(tmp(tmp2));
            SpS = [SpS; length(data)/((stop-start)/30000)];
            if s == 2
                if u == 1
                    D = stop-start; % 30
                    edges = [1:steps:D+1];
                end

                data = data-start+1;
                fr = histcounts(data,edges);
                inbetwn = [inbetwn;fr];
            end

        end
        currSpS = [currSpS SpS];
        %         if s == 2
        %         subplot(4,2,i)
        % % imagesc(inbetwn)
        % plot(mean(inbetwn))
        %         end

        run = running(startN:stopN);
        if s == 2
            subplot(4,2,i)
            plot(run)
        end
        currCpS = [currCpS sum(run)/((stopN-startN)/400)];
    end
    allSpS = [allSpS;currSpS]; allCpS = [allCpS;currCpS];

end
%% single cells - compare NDs
binSizeN = 0.02; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
D = 30000*5; % 30
prestim = 30000;
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];
D2 = 30000*12;
edges2 = [1:steps:D2+1];

ar2take =2; %1=SCs, 2=SCm, 3=PAGd,4=RSPgc, 5=RSPo,6=PAGl
stim1 = 31;
goodthr = 2;
dosingle = 1;

LOOM = []; DIMM = []; loomG = [];cellcntr=0;
for d = 1:length(allDATA)
    eid = experimentID(d);
    if brainarea2(d)<ar2take+1 && brainarea2(d)>ar2take-1 %1=sSC, 2 = dSC, 3 = PAG, 4 = cortex
        % return
        curr = allDATA{d};
        StimOnset_spikes = expInfo{eid,3};
        stimTypes = expInfo{eid,2};
        for s = 1:2
            % if s == 1
            %     stimnow = stim1;
            % else
            %     stimnow = stim2;
            % end
            sts = find(stimTypes{s}==stim1);%
            tmp = find(stimTypes{s}==stim1+10);
            sts = [sts; tmp];
            for o = 1:length(sts)
                if s == 1 && o == 1
                    cellcntr = cellcntr+1;
                end
                st = StimOnset_spikes{s}(sts(o))-prestim;
                tmp = find(curr>=st);
                times = curr(tmp);
                times = times - st + 1;
                tmp = find(times<D);
                times = times(tmp);
                fr = histcounts(times,edges);
                if s == 1
                    LOOM = [LOOM;fr];
                    % loomG = [loomG;genotype2(d)];
                else
                    DIMM = [DIMM;fr];
                end
            end
        end
        % if ~isempty(find(LOOM~=DIMM))
        %     return
        % end

    end
end

figure
col = 'kb';
for g = 0:1

    if g == 0
        data = LOOM;%per cell and stimulation
    else
        data = DIMM;
    end
    if dosingle == 1
        data2 = [];
        for d = 1:3:size(data,1)
            curr = data(d:d+2,:);
            curr = nanmean(curr);
            data2 = [data2;curr];
        end
        data = data2;
    end
    preda = data(:,1:1/binSizeN-1);
    bck = mean(preda,2);
    st = std(preda,[],2);
    data = (data - repmat(bck,1,size(data,2)))./repmat(st,1,size(data,2));
    tmp = find(data==inf); data(tmp) = NaN;
    if g == 0
        good = find(~isnan(data(:,1)));
    end
    if g == 0
        datal = data;
    else
        datad = data;
    end
end

mx = max(datal(:,1/binSizeN:2/binSizeN),[],2);
mx2 = max(datad(:,1/binSizeN:2/binSizeN),[],2);
g1 = find(mx>goodthr);
g2 = find(mx2>goodthr);
good = unique([g1;g2]);
% good = good(good2);
datad = datad(good,:);
datal = datal(good,:);

[mxl,ll] = max(datal(:,1/binSizeN:2/binSizeN),[],2); ll = ll.*binSizeN;
[mxd,ld] = max(datad(:,1/binSizeN:2/binSizeN),[],2);ld = ld.*binSizeN;

[mxl2,ll2] = max(datal(:,1/binSizeN:1/binSizeN+0.05/binSizeN),[],2); ll2 = ll2.*binSizeN;
[mxd2,ld2] = max(datad(:,1/binSizeN:1/binSizeN+0.05/binSizeN),[],2);ld2 = ld2.*binSizeN;


subplot(3,3,1)
mxlt = mxl; tmp = find(isnan(mxl)); mxlt(tmp) = -10;
[s1,s2] = sort(mxlt,'descend');
imagesc(datal(s2,:),[0 3])
colormap(gca,flipud(gray))
hold on
plot([1/binSizeN 1/binSizeN],[0.5 size(datal,1)+0.5],'-m')
plot([2/binSizeN 2/binSizeN],[0.5 size(datal,1)+0.5],'-m')

subplot(3,3,4)
imagesc(datad(s2,:),[0 3])
colormap(gca,flipud(gray))
hold on
plot([1/binSizeN 1/binSizeN],[0.5 size(datal,1)+0.5],'-m')
plot([2/binSizeN 2/binSizeN],[0.5 size(datal,1)+0.5],'-m')

subplot(3,3,7)
plot(nanmean(datal),'-','color',col(1))
hold on
plot(nanmean(datad),'-','color',col(2))
ylim =get(gca,'ylim');
plot([1/binSizeN 1/binSizeN],[-0.5 5],'-m')
plot([2/binSizeN 2/binSizeN],[-0.5 5],'-m')
axis([1 size(datal,2) -0.5 5])





subplot(3,3,2)

scatter(mxl,mxd,5,col(g+1))
hold on
plot([0 50],[ 0 50],'--k')
tmp = find(~isnan(mxl)); tmp2 = find(~isnan(mxd));
tk = intersect(tmp,tmp2);
[r,p] = corrcoef(mxl(tk),mxd(tk));
unrestricted_model = fitlm(mxl(tk), mxd(tk));
[pValue, Fstat, h] = coefTest(unrestricted_model, [0, 1]);
coefficients = unrestricted_model.Coefficients.Estimate; % [intercept; slope]
intercept = coefficients(1);
slope = coefficients(2);
x_fit = linspace(0, 50, 100)'; % Create a range of x values for the fitted line
y_fit = intercept + slope * x_fit;
plot(x_fit,y_fit,'-k')
xlabel('max response ND3')
ylabel('max response ND0')
axis([0 50 0 50])
if h == 1
    title(['r=',num2str(r(1,2)),', p=',num2str(p(1,2)),'; lin. fit is different from y=x'])
else
    title(['r=',num2str(r(1,2)),', p=',num2str(p(1,2)),'; lin. fit is not different from y=x'])
end
% F-statistics


subplot(3,3,3)
pidx = (mxl-mxd)./(mxl+mxd);
% hs = histcounts(pidx,-1:0.1:1);
% plot(-0.95:0.1:1,hs./sum(hs),'-','color',col(g+1))
c = cdfplot(pidx);
set(c,'color',col(g+1))
hold on
xlabel('pref. index (ND3-ND0)/(ND3+ND0)')
hold on
plot([0 0],[0 1],'-k')
axis([-1 1 0 1])
set(gca,'ytick',0:0.25:1)

subplot(3,3,5)
%    hs = histcounts(mxl,0:40);
% plot(0.5:40,hs./sum(hs),'-','color',col(g+1))
c = cdfplot(mxl);
set(c,'color',col(1))
hold on
c = cdfplot(mxd);
set(c,'color',col(2))
title('loom peak responses')
xlabel('peak (z-score)')
axis([-5 40 0 1])
text(20,0.4,['median = ',num2str(nanmedian(mxl))],'color',col(1))
text(20,0.6,['median = ',num2str(nanmedian(mxd))],'color',col(2))

subplot(3,3,6)
%    hs = histcounts(mxl,0:40);
% plot(0.5:40,hs./sum(hs),'-','color',col(g+1))
c = cdfplot(ll);
set(c,'color',col(1))
hold on
c = cdfplot(ld);
set(c,'color',col(2))
title('loom latency responses')
xlabel('latency (seconds)')
axis([0 1.5 0 1])
text(0.5,0.2,['median = ',num2str(nanmedian(ll))],'color',col(1))
text(0.5,0.4,['median = ',num2str(nanmedian(ld))],'color',col(2))

subplot(3,3,8)
%    hs = histcounts(mxl,0:40);
% plot(0.5:40,hs./sum(hs),'-','color',col(g+1))
c = cdfplot(mxl2);
set(c,'color',col(1))
hold on
c = cdfplot(mxd2);
set(c,'color',col(2))
title('loom early peak responses')
xlabel('peak (z-score)')
axis([-5 40 0 1])
text(20,0.4,['median = ',num2str(nanmedian(mxl2))],'color',col(1))
text(20,0.6,['median = ',num2str(nanmedian(mxd2))],'color',col(2))





subplot(3,3,9)
sxl = sum(datal(:,1/binSizeN:3/binSizeN),2);
sxd = sum(datad(:,1/binSizeN:3/binSizeN),2);
c = cdfplot(sxl);
set(c,'color',col(1))
hold on
c = cdfplot(sxd);
set(c,'color',col(2))
title('AUC looming')


%% single cells - compare stimuli
binSizeN = 0.02; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
D = 30000*5; % 30
prestim = 30000;
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];
D2 = 30000*12;
edges2 = [1:steps:D2+1];

ar2take =6; %1=SCs, 2=SCm, 3=PAGd,4=RSPgc, 5=RSPo,6=PAGl
stim1 = 31;
stim2 = 34;
nd = 2;%1 = ND3, 2 = ND0
goodthr = 3;
dosingle = 1;

LOOM = []; DIMM = []; loomG = [];
for d = 1:length(allDATA)
    eid = experimentID(d);
    if brainarea2(d)<ar2take+1 && brainarea2(d)>ar2take-1 %1=sSC, 2 = dSC, 3 = PAG, 4 = cortex
        % return
        curr = allDATA{d};
        StimOnset_spikes = expInfo{eid,3};
        stimTypes = expInfo{eid,2};
        for s = 1:2
            if s == 1
                stimnow = stim1;
            else
                stimnow = stim2;
            end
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
                if s == 1
                    LOOM = [LOOM;fr];
                    % loomG = [loomG;genotype2(d)];
                else
                    DIMM = [DIMM;fr];
                end
            end
        end
        % if ~isempty(find(LOOM~=DIMM))
        %     return
        % end

    end
end

figure
col = 'kb';
for g = 0:1

    if g == 0
        data = LOOM;%per cell and stimulation
    else
        data = DIMM;
    end
    if dosingle == 1
        data2 = [];
        for d = 1:3:size(data,1)
            curr = data(d:d+2,:);
            curr = nanmean(curr);
            data2 = [data2;curr];
        end
        data = data2;
    end
    preda = data(:,1:1/binSizeN-1);
    bck = mean(preda,2);
    st = std(preda,[],2);
    data = (data - repmat(bck,1,size(data,2)))./repmat(st,1,size(data,2));
    tmp = find(data==inf); data(tmp) = NaN;
    if g == 0
        good = find(~isnan(data(:,1)));
    end
    if g == 0
        datal = data;
    else
        datad = data;
    end
end

mx = max(datal(:,1/binSizeN:2/binSizeN),[],2);
mx2 = max(datad(:,1/binSizeN:2/binSizeN),[],2);
g1 = find(mx>goodthr);
g2 = find(mx2>goodthr);
good = unique([g1;g2]);
% good = good(good2);
datad = datad(good,:);
datal = datal(good,:);

[mxl,ll] = max(datal(:,1/binSizeN:2/binSizeN),[],2); ll = ll.*binSizeN;
[mxd,ld] = max(datad(:,1/binSizeN:2/binSizeN),[],2);ld = ld.*binSizeN;

[mxl2,ll2] = max(datal(:,1/binSizeN:1/binSizeN+0.05/binSizeN),[],2); ll2 = ll2.*binSizeN;
[mxd2,ld2] = max(datad(:,1/binSizeN:1/binSizeN+0.05/binSizeN),[],2);ld2 = ld2.*binSizeN;


subplot(3,3,1)
mxlt = mxl; tmp = find(isnan(mxl)); mxlt(tmp) = -10;
[s1,s2] = sort(mxlt,'descend');
imagesc(datal(s2,:),[0 3])
colormap(gca,flipud(gray))
hold on
plot([1/binSizeN 1/binSizeN],[0.5 size(datal,1)+0.5],'-m')
plot([2/binSizeN 2/binSizeN],[0.5 size(datal,1)+0.5],'-m')

subplot(3,3,4)
imagesc(datad(s2,:),[0 3])
colormap(gca,flipud(gray))
hold on
plot([1/binSizeN 1/binSizeN],[0.5 size(datal,1)+0.5],'-m')
plot([2/binSizeN 2/binSizeN],[0.5 size(datal,1)+0.5],'-m')

subplot(3,3,7)
plot(nanmean(datal),'-','color',col(1))
hold on
plot(nanmean(datad),'-','color',col(2))
ylim =get(gca,'ylim');
plot([1/binSizeN 1/binSizeN],[-0.5 5],'-m')
plot([2/binSizeN 2/binSizeN],[-0.5 5],'-m')
axis([1 size(datal,2) -0.5 5])





subplot(3,3,2)

scatter(mxl,mxd,5,col(g+1))
hold on
plot([0 50],[ 0 50],'-k')
tmp = find(~isnan(mxl)); tmp2 = find(~isnan(mxd));
tk = intersect(tmp,tmp2);
[r,p] = corrcoef(mxl(tk),mxd(tk));
xlabel('max response loom')
ylabel('max response dimm')
axis([0 50 0 50])
title(['r=',num2str(r(1,2))])

subplot(3,3,3)
pidx = (mxl-mxd)./(mxl+mxd);
% hs = histcounts(pidx,-1:0.1:1);
% plot(-0.95:0.1:1,hs./sum(hs),'-','color',col(g+1))
c = cdfplot(pidx);
set(c,'color',col(g+1))
hold on
xlabel('pref. index (loom-dimm)/(loom+dimm)')
hold on
plot([0 0],[0 1],'-k')
axis([-1 1 0 1])
set(gca,'ytick',0:0.25:1)

subplot(3,3,5)
%    hs = histcounts(mxl,0:40);
% plot(0.5:40,hs./sum(hs),'-','color',col(g+1))
c = cdfplot(mxl);
set(c,'color',col(1))
hold on
c = cdfplot(mxd);
set(c,'color',col(2))
title('loom peak responses')
xlabel('peak (z-score)')
axis([-5 40 0 1])
text(20,0.4,['median = ',num2str(nanmedian(mxl))],'color',col(1))
text(20,0.6,['median = ',num2str(nanmedian(mxd))],'color',col(2))

subplot(3,3,6)
%    hs = histcounts(mxl,0:40);
% plot(0.5:40,hs./sum(hs),'-','color',col(g+1))
c = cdfplot(ll);
set(c,'color',col(1))
hold on
c = cdfplot(ld);
set(c,'color',col(2))
title('loom latency responses')
xlabel('latency (seconds)')
axis([0 1.5 0 1])
text(0.5,0.2,['median = ',num2str(nanmedian(ll))],'color',col(1))
text(0.5,0.4,['median = ',num2str(nanmedian(ld))],'color',col(2))

subplot(3,3,8)
%    hs = histcounts(mxl,0:40);
% plot(0.5:40,hs./sum(hs),'-','color',col(g+1))
c = cdfplot(mxl2);
set(c,'color',col(1))
hold on
c = cdfplot(mxd2);
set(c,'color',col(2))
title('loom early peak responses')
xlabel('peak (z-score)')
axis([-5 40 0 1])
text(20,0.4,['median = ',num2str(nanmedian(mxl2))],'color',col(1))
text(20,0.6,['median = ',num2str(nanmedian(mxd2))],'color',col(2))





subplot(3,3,9)
sxl = sum(datal(:,1/binSizeN:3/binSizeN),2);
sxd = sum(datad(:,1/binSizeN:3/binSizeN),2);
c = cdfplot(sxl);
set(c,'color',col(1))
hold on
c = cdfplot(sxd);
set(c,'color',col(2))
title('AUC looming')



%% spontaneous running events take 2

figure
areatodo = 1;
runthrsh = 20;

allSPIKE0 = []; allRUN0 = [];
allSPIKE3 = []; allRUN3 = [];
allnSPIKE0 = []; allnRUN0 = [];
allnSPIKE3 = []; allnRUN3 = [];
cellID0 = []; cellID3 = [];
cellID0n = []; cellID3n = [];
brainA0 = []; brainA3 = [];
brainA0n = []; brainA3n = [];
id = unique(experimentID);
binSizeN = 0.02; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
SFglx = 30000;
steps = binSizeN*SFglx;
D = 300000;
edges = [1:steps:D+1];
ucnt = 0;
for i = 1:length(id)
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
    tmp = find(brainarea2(unts)>0);%==areatodo
    if ~isempty(tmp)
        unts = unts(tmp);
        dtexp = date_exp(unts(1),:);
        BA = brainarea2(unts);
        fl = dir(fullfile(pBase,dtexp(1:6),dtexp(8:end),'NPX','0*'));
        load(fullfile(fl.folder,fl.name,'metaProcessing'))
        load(fullfile(fl.folder,fl.name,'allTriggers'))


        endND3 = expInfo{i,3}{1}(end)+90000;
        endND0 = expInfo{i,3}{2}(end)+90000;
        L = [];
        for t = 1:length(allTriggers{1})
            L = [L;length(allTriggers{1}{t})];
        end
        [m1,m2] = max(L);
        tmp = find(allTriggers{1}{m2}<endND0);
        D = diff(allTriggers{1}{m2}(tmp));

        tmp2 = find(D>35000);tmp2 = tmp2(end);
        tmp3 = find(D(tmp2:end)<25000);
        if isempty(tmp3)
            tmp3 = tmp2;
        else
            tmp3 = tmp2+tmp3(end);
        end
        startND0 = allTriggers{1}{m2}(tmp3);

        % P = expInfo{i,9};

        STIM = zeros(ceil(endND0),1);
        for ss = 1:3
            stim =  expInfo{i,3}{ss};
            for j = 1:length(stim)
                STIM(stim(j):stim(j)+300000) = 1;
            end
        end


        for s = 1:2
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

            runnow = running(startN:stopN);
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
                if isempty(find(D(l:l+4000)>1))
                    onset2 = [onset2 moving(l-2000)];
                end
            end
            if length(onset2)>10
                onset2 = onset2(1:length(onset2)/10:end);
            end

            cucnt = ucnt;
            cucnt2 = ucnt;

            RUN = []; SPIKE = []; cid = [];rid = []; bA = [];
            for o = 1:length(onset)
                if onset(o)+2000<length(runnow) && onset(o)-2000>1
                    R = runnow(onset(o)-2000:onset(o)+2000); %5sec
                    R = resample(R,length(edges)-1,length(R));
                    rid = [rid;o];
                    spks = [];
                    for u = 1:length(unts)
                        cucnt = cucnt+1;
                        cid = [cid;cucnt];
                        data = allDATA{unts(u)};
                        tmp = find(data>=onset(o)/SFnt*SFglx-150000);%-5sec
                        tmp2 = find(data(tmp)<=onset(o)/SFnt*SFglx+150000);
                        data = data(tmp(tmp2))-onset(o)/SFnt*SFglx+150000+1;
                        fr = histcounts(data,edges);
                        % bck = mean(fr(1:2/binSizeN));
                        % st = std(fr(1:2/binSizeN));
                        % fr = (fr-bck)./st;
                        % tmp = find(fr==Inf); fr(tmp) = NaN;
                        spks = [spks;fr];
                                            bA = [bA;BA(u)];

                    end
                    cucnt = ucnt;
                    SPIKE = [SPIKE;spks];
                    RUN = [RUN;repmat(R,size(spks,1),1)];
                end
            end

            RUN2 = []; SPIKE2 = []; cid2 = [];bAn =[];
            for o = 1:length(onset2)
                if onset2(o)+2000<length(runnow) && onset2(o)-2000>1
                    R = runnow(onset2(o)-2000:onset2(o)+2000); %5sec
                    R = resample(R,length(edges)-1,length(R));
                    spks = [];
                    for u = 1:length(unts)
                        cucnt2 = cucnt2+1;
                        cid2 = [cid2;cucnt2];
                        data = allDATA{unts(u)};
                        tmp = find(data>=onset2(o)/SFnt*SFglx-150000);%-5sec
                        tmp2 = find(data(tmp)<=onset2(o)/SFnt*SFglx+150000);
                        data = data(tmp(tmp2))-onset2(o)/SFnt*SFglx+150000+1;
                        fr = histcounts(data,edges);
                        % bck = mean(fr(1:2/binSizeN));
                        % st = std(fr(1:2/binSizeN));
                        % fr = (fr-bck)./st;
                        % tmp = find(fr==Inf); fr(tmp) = NaN;
                        spks = [spks;fr];
                         bAn = [bAn;BA(u)];
                    end
                    cucnt2 = ucnt;
                    SPIKE2 = [SPIKE2;spks];
                    RUN2 = [RUN2;repmat(R,size(spks,1),1)];
                    % bAn = [bAn;repmat(BA(u),size(spks,1),1)];
                end
            end

            if s == 1
                allSPIKE3 = [allSPIKE3;SPIKE]; allRUN3 = [allRUN3;RUN];
                cellID3 = [cellID3;cid];  cellID3n = [cellID3n;cid2];
                allnSPIKE3 = [allnSPIKE3;SPIKE2]; allnRUN3 = [allnRUN3;RUN2];
                brainA3n = [brainA3n;bAn]; brainA3 = [brainA3;bA];
            else
                allSPIKE0 = [allSPIKE0;SPIKE]; allRUN0 = [allRUN0;RUN];
                cellID0 = [cellID0;cid]; cellID0n = [cellID0n;cid2];
                allnSPIKE0 = [allnSPIKE0;SPIKE2]; allnRUN0 = [allnRUN0;RUN2];
                 brainA0n = [brainA0n;bAn]; brainA0 = [brainA0;bA];
            end
            subplot(2,8,i+(s-1)*8)
            % imagesc(SPIKE)
            plot(nanmean(SPIKE))
            hold on
            plot(mean(RUN)/500)
            title([int2str(length(rid)),' runs / ',int2str(size(spks,1)),' cells'])
        end
    end
    ucnt = ucnt + length(unts);
end

%% ... continuation
SPIKE0 = [];
SPIKE3 = [];
RUN0 = [];
RUN3 = [];
nSPIKE0 = [];
nSPIKE3 = [];
nRUN0 = [];
nRUN3 = [];


uid0 = unique(cellID0);
for u = 1:length(uid0)
    tmp = find(cellID0==uid0(u));
    data = allSPIKE0(tmp,:);
    M = nanmean(data,1);
    SPIKE0 = [SPIKE0;M];
    RUN0 = [RUN0;nanmean(allRUN0(tmp,:),1)];
    tmp = find(cellID0n==uid0(u));
    data = allnSPIKE0(tmp,:);
    M = nanmean(data,1);
    nSPIKE0 = [nSPIKE0;M];
    nRUN0 = [nRUN0;nanmean(allnRUN0(tmp,:),1)];

end
uid3 = unique(cellID3);
for u = 1:length(uid3)
    tmp = find(cellID3==uid3(u));
    data = allSPIKE3(tmp,:);
    M = nanmean(data,1);
    SPIKE3 = [SPIKE3;M];
    RUN3 = [RUN3;nanmean(allRUN3(tmp,:),1)];
    tmp = find(cellID3n==uid3(u));
    data = allnSPIKE3(tmp,:);
    M = nanmean(data,1);
    nSPIKE3 = [nSPIKE3;M];
    nRUN3 = [nRUN3;nanmean(allnRUN3(tmp,:),1)];
end
[s33,~] = max(SPIKE3(:,40:50)');%running starts at 5/binSizeN, we want 500ms before + bin of running
[s00,~] = max(SPIKE0(:,40:50)');
[r33,~] = max(RUN3(:,50:end)');
[r00,~] = max(RUN0(:,50:end)');
[ns33,~] = max(nSPIKE3(:,40:50)');%running starts at 5/binSizeN, we want 500ms before + bin of running
[ns00,~] = max(nSPIKE0(:,40:50)');
[nr33,~] = max(nRUN3(:,50:end)');
[nr00,~] = max(nRUN0(:,50:end)');

if areatodo == 1
    tit = 'sSC';
elseif areatodo == 2
    tit = 'dSC';
elseif areatodo == 6
    tit = 'PAGl';
end

figure
subplot(3,4,1)
scatter(s00,s33,5,'k')
hold on
plot([0 3],[0 3],'-b')
% plot([1 1],[0 3],'--b')
% plot([0 3],[1 1],'--b')
tmp = find(~isnan(s00));
tmp2 = find(~isnan(s33(tmp)));
tmp = tmp(tmp2);
P = polyfit(s00(tmp),s33(tmp),1);
yfit = P(1)*s00(tmp)+P(2);
hold on;
% plot(s00(tmp),yfit,'r-.');

axis([0 3 0 3])
xlabel('peak pre-running z-score ND0')
ylabel('peak pre-running z-score ND3')

subplot(3,4,5)
D =  s33(tmp)-s00(tmp);
N = find(D<0);
histogram(D)
title(['median diff. ND3-ND0: ',num2str(round(median(D)*100)/100),'; ',int2str(100/length(tmp)*length(N)),' % cells with ND3<ND0'])

subplot(3,4,4)
data = smooth(nanmean(SPIKE0),5);
plot(data,'-b')
hold on
data = smooth(nanmean(SPIKE3),5);
ylim = get(gca,'ylim');
plot([50 50],[ylim(1) ylim(2)],'--k')
plot(data,'-k')
ylabel('mean z-score')
title('spont. running event aligned')

data = smooth(nanmean(nSPIKE0),5);
plot(data,'--b')
data = smooth(nanmean(nSPIKE3),5);
plot(data,'--k')
legend('ND0','','ND3','ND0_noevent','ND3_noevent','interpreter','none')


subplot(3,4,6)
h = histcounts(s00,0:0.5:5);
plot(0.25:0.5:4.75,h./sum(h),'-b')
hold on
h = histcounts(s33,0:0.5:5);
plot(0.25:0.5:4.75,h./sum(h),'-k')
h = histcounts(ns00,0:0.5:5);
plot(0.25:0.5:4.75,h./sum(h),'--b')
h = histcounts(ns33,0:0.5:5);
plot(0.25:0.5:4.75,h./sum(h),'--k')
xlabel('peak pre-running z-score')
ylabel('%cells')

subplot(3,4,2)
[x1,x2] = sort(s33,'descend');
imagesc(SPIKE3(x2,:),[-0.5 2])
colmapnew = cmocean('balance',120,'pivot',0);
colormap(gca,colmapnew)
hold on
plot([50 50],[0.5 length(s33)+0.5],'-k')
title([tit,' - ND3'])

subplot(3,4,3)
[x1,x2] = sort(s00,'descend');
imagesc(SPIKE0(x2,:),[-0.5 2])
colmapnew = cmocean('balance',120,'pivot',0);
colormap(gca,colmapnew)
hold on
plot([50 50],[0.5 length(s00)+0.5],'-k')
title([tit,' - ND0'])

subplot(3,4,9)
[x1,x2] = sort(ns33,'descend');
imagesc(nSPIKE3(x2,:),[-0.5 2])
colmapnew = cmocean('balance',120,'pivot',0);
colormap(gca,colmapnew)
hold on
plot([50 50],[0.5 length(s33)+0.5],'-k')
title([tit,' - ND3-norun'])

subplot(3,4,10)
[x1,x2] = sort(ns00,'descend');
imagesc(nSPIKE0(x2,:),[-0.5 2])
colmapnew = cmocean('balance',120,'pivot',0);
colormap(gca,colmapnew)
hold on
plot([50 50],[0.5 length(s00)+0.5],'-k')
title([tit,' - ND0-norun'])

subplot(3,4,7)
ur0 = unique(allRUN0,'rows');
ur3 = unique(allRUN3,'rows');
plot(nanmean(ur0),'-b')
hold on
plot(nanmean(ur3),'-k')
title('mean running speed')

subplot(3,4,11)
ur0 = unique(allnRUN0,'rows');
ur3 = unique(allnRUN3,'rows');
plot(nanmean(ur0),'-b')
hold on
plot(nanmean(ur3),'-k')
title('mean running speed')

subplot(3,4,8)
% scatter(s00,r00,5,'c')
% hold on
% scatter(s33,r33,5,'k')
h = histcounts(s00./r00,-0.01:0.002:0.09);
plot(-0.0090:0.002:0.09,h./sum(h),'-b')
hold on
h = histcounts(s33./r33,-0.01:0.002:0.09);
plot(-0.0090:0.002:0.09,h./sum(h),'-k')
h = histcounts(ns00./nr00,-0.01:0.002:0.09);
plot(-0.0090:0.002:0.09,h./sum(h),'--b')
h = histcounts(ns33./nr33,-0.01:0.002:0.09);
plot(-0.0090:0.002:0.09,h./sum(h),'--k')
xlabel('firing/running')

subplot(3,4,12)
S = sum(SPIKE0(:,40:50),2);
c = cdfplot(S);
set(c,'color','b')
hold on
S = sum(SPIKE3(:,40:50),2);
c = cdfplot(S);
set(c,'color','k')
S = sum(nSPIKE0(:,40:50),2);
c = cdfplot(S);
set(c,'color','b','linestyle','--')
S = sum(nSPIKE3(:,40:50),2);
c = cdfplot(S);
set(c,'color','k','linestyle','--')
title('AUC 1sec pre-run')

% figure
% [s3,~] = max(allSPIKE3(:,10:end)');
% [r3,~] = max(allRUN3(:,10:end)');
% [s0,~] = max(allSPIKE0(:,10:end)');
% [r0,~] = max(allRUN0(:,10:end)');
%
% scatter(s3,r3,5,'k')
% hold on
% scatter(s0,r0,5,'r')
% xlabel('z-score neurons')
% ylabel('running speed')
%% === project with Sebastian ===
%prepare data
binSizeN = 0.02; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
D = 30000*5; % 30
prestim = 30000;
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];

stimone = 31;
s = 1; %N3 or N0
STIMDATA = [];
BRAINDATA = [];
RUNDATA = [];

for d = 1:length(allDATA)
    eid = experimentID(d);
    brna = brainarea2(d);
    curr = allDATA{d};
    running = expInfo{eid,8};
    StimOnset_spikes = expInfo{eid,3};
    stimTypes = expInfo{eid,2};
    sts = find(stimTypes{s}==stimone);%looming
    tmp = find(stimTypes{s}==stimone+10);
    sts = [sts; tmp];
    for o = 1:length(sts)
        st = StimOnset_spikes{s}(sts(o))-prestim;
        strun = st/SFglx.*SFnt;
        Drun = D/SFglx.*SFnt;
        tmp = find(curr>=st);
        times = curr(tmp);
        times = times - st + 1;
        tmp = find(times<D);
        times = times(tmp);
        fr = histcounts(times,edges);
        STIMDATA = [STIMDATA;fr];
        BRAINDATA = [BRAINDATA;brna];
        run = running(strun:Drun+strun);
        RUNDATA = [RUNDATA;run];
    end
end
KEEP = STIMDATA;
%% --- continued Singular value decomposition
dorun = 0;
% STIMDATA = allSPIKE3(:,126:375);
STIMDATA = allSPIKE0(:,:);
BRAINS = [brainA0];

[U, S, V] = svd(STIMDATA, 'econ'); % 'econ' is similar to full_matrices=False
S = diag(S); % Extract diagonal elements to get vector of singular values
Vh = V'; % In MATLAB, svd returns V, not Vh (conjugate transpose)

% Reconstruct M from U, S, Vh
M_reconstructed = U * diag(S) * Vh;
reconstruction_accuracy = isequal(round(STIMDATA, 10), round(M_reconstructed, 10)); % Similar to np.allclose

% Keep only the 10 biggest singular values
S_thresholded = S;
S_thresholded(11:end) = 0; % MATLAB uses 1-based indexing

S_thresholded2 = S;
S_thresholded2(1:5) = 0;

% Reconstruct low rank approximation
M_approx = U * diag(S_thresholded) * Vh;
M_approx2 = U * diag(S_thresholded2) * Vh;
M_sanity = U * diag(S) * Vh;

if dorun == 1
    [Ur, Sr, Vr] = svd(RUNDATA, 'econ'); % 'econ' is similar to full_matrices=False
    Sr = diag(Sr); % Extract diagonal elements to get vector of singular values
    Vhr = Vr'; % In MATLAB, svd returns V, not Vh (conjugate transpose)

    % Reconstruct M from U, S, Vh
    R_reconstructed = Ur * diag(Sr) * Vhr;
    reconstruction_accuracy = isequal(round(RUNDATA, 10), round(R_reconstructed, 10)); % Similar to np.allclose

    % Keep only the 10 biggest singular values
    SR_thresholded = Sr;
    SR_thresholded(11:end) = 0; % MATLAB uses 1-based indexing

    SR_thresholded2 = Sr;
    SR_thresholded2(1) = 0;

    % Reconstruct low rank approximation
    R_approx = Ur * diag(SR_thresholded) * Vhr;
    R_approx2 = Ur * diag(SR_thresholded2) * Vhr;
    R_sanity = Ur * diag(Sr) * Vhr;
end

% Plot singular values
figure;
loglog(S, 'x');
hold on
% loglog(S_thresholded,'x')
% loglog(S_thresholded2,'x')
title('stimulus');
xlabel('Index');
ylabel('Singular Value');
axis([1 500 10 1000])
grid on;

if dorun == 1
    figure;
    loglog(Sr, 'x');
    hold on
    loglog(SR_thresholded,'x')
    loglog(SR_thresholded2,'x')
    title('Singular Values (Log-Log Scale)');
    xlabel('Index');
    ylabel('Singular Value');
    grid on;
end

figure
subplot(1,3,1)
imagesc(STIMDATA,[0 5])
colormap(flipud(gray))
title('original data 20ms bins')
subplot(1,3,2)
imagesc(M_sanity,[0 5])
colormap(flipud(gray))
title('sanity check - full reconstruction')
subplot(1,3,3)
imagesc(M_approx,[0 5])
colormap(flipud(gray))
title('reconstruction with top 10')

if dorun == 1

    figure
    subplot(1,3,1)
    imagesc(RUNDATA,[0 50])
    colormap(flipud(gray))
    title('original data 20ms bins')
    subplot(1,3,2)
    imagesc(R_sanity,[0 50])
    colormap(flipud(gray))
    title('sanity check - full reconstruction')
    subplot(1,3,3)
    imagesc(R_approx,[0 50])
    colormap(flipud(gray))
    title('reconstruction with top 10')
end

%% --- continued: do some plotting
[m1,m2] = max(STIMDATA(:,50:100),[],2);
[s1,s2] = sort(m2);

figure
subplot(1,3,1)
imagesc(STIMDATA(s2,:),[0 5])
subplot(1,3,2)
imagesc(M_approx(s2,:),[0 5])
subplot(1,3,3)
imagesc(M_approx2(s2,:),[0 5])
colormap(flipud(gray))


figure
plot(mean(STIMDATA,1))
hold on
plot(mean(M_approx,1))
plot(mean(M_approx2,1))

if dorun == 1

    figure
    plot(mean(RUNDATA,1))
    hold on
    plot(mean(R_approx,1))
    plot(mean(R_approx2,1))

    figure
    subplot(1,2,1)
    imagesc(RUNDATA,[0 5])
    subplot(1,2,2)
    imagesc(RUNDATA-R_approx2,[0 5])
    colormap(flipud(gray))
end
%% --- continued for spontaneous runs
% BRAINS = BRAINDATA;
BU = unique(BRAINS);
figure
for b = 1:length(BU)
    tmp = find(BRAINS == BU(b));
    subplot(3,3,b)
    plot(mean(STIMDATA(tmp,:),1))
    hold on
    plot(mean(M_approx(tmp,:),1))
    
    plot(mean(M_approx2(tmp,:),1))
end

figure
for b = 1:length(BU)
    tmp = find(BRAINS == BU(b));
    subplot(3,3,b)
    
    imagesc(M_approx2(tmp,:))
    colormap(flipud(gray))
end


