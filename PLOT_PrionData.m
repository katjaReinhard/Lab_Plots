clear
close all
clc
%% === paths ===

% pBase = '/media/NAS1/Data';
% pHelper = '/media/NAS1/Code/Lab_Helpers';
% pData = '/media/NAS1/Data/Neuropixels_singleCells';
% pProject = '/media/NAS1/Projects/Prion project/Neuropixel';
pBase = 'N:\Data';
pHelper = 'N:\Code\Lab_Helpers';
pData = 'N:\Data\Neuropixels_singleCells';
pProject = 'N:\Projects\Prion project\Neuropixel';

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
    emptyCells = cellfun(@isempty, now);
    if ~ischar(now{1})
        if ~isempty(find(emptyCells==1))
        [now{emptyCells}] = deal(0);
        end
        now = cell2mat(now);
    end
    curr = unique(now);
    disp(' ')
    disp(['for column ',int2str(c+1),' "',colInfo{c},'", the following choices are available:'])
    disp(curr)
end
%% add what data to extract
columns2check = [4,4];%[2]
info2check = {'ZH3_ko','ZH3_wt'};%{'000072'} to choose all data from experiment 72
columns2check2 = [13];%quality
info2check2 = {2};
excludit = {};%excludit = {'20240925b'};

loaddataset = 1;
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
load(fullfile(pProject,'dataset_20250305.mat'))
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
%% simple spontaneous firing rates => very slow
% firingRates = cell(size(allDATA,1),1);
% for d = 1:length(allDATA)
%     eid = experimentID(d);
%     curr = allDATA{d};
%     StimOnset_spikes = expInfo{eid,3};
%     data = [];strt = 1;
%     for s = 1:length(StimOnset_spikes)
%         for t = 1:length(StimOnset_spikes{s})
%             if strt<round(StimOnset_spikes{s}(t))
%                 take = strt:round(StimOnset_spikes{s}(t));
%                 strt = round(StimOnset_spikes{s}(t)+8*30000);
%             end
%             tmp = find(curr>=take(1));
%             tmp2 = find(curr(tmp)<take(end));
%             spks = curr(tmp(tmp2));
%             scs = (take(end)-take(1))/30000;
%             data = [data length(spks)/scs];
%         end
%     end
%     firingRates{d} = data;
% end
%% approxFiringRates => faster
approxFiringRates = [];
% collect firing rates across whole ND3 and ND0 recordings
for d = 1:length(allDATA)
    eid = experimentID(d);
    curr = allDATA{d};
    StimOnset_spikes = expInfo{eid,3};
    ND3end = round(StimOnset_spikes{1}(end))+5*30000;
    ND0start = round(StimOnset_spikes{2}(1)-10*60*30000);
    ND0end = round(StimOnset_spikes{2}(end))+5*30000;
    if ~isempty(curr)
        tmp1 = find(curr<ND3end);
        dat1 = curr(tmp1);
        if ~isempty(dat1)
            scs1 = (dat1(end)-dat1(1))/30000;
            scs1 = length(dat1)/scs1;
        else
            scs1 = 0;
        end
        tmp2 = find(curr>=ND0start);
        tmp22 = find(curr(tmp2)<ND0end);
        tmp2 = tmp2(tmp22);
        dat2 = curr(tmp2);
        if ~isempty(dat2)
            scs2 = (dat2(end)-dat2(1))/30000;
            scs2 = length(dat2)/scs2;
        else
            scs2 = 0;
        end
        approxFiringRates = [approxFiringRates;scs1 scs2];
    else
        approxFiringRates = [approxFiringRates;0 0];
    end

end

% collect firing rates in time before visual stimuli started
approxFiringRatesspont = [];
for d = 1:length(allDATA)
    eid = experimentID(d);
    curr = allDATA{d};
    StimOnset_spikes = expInfo{eid,3};
    ND3end = round(StimOnset_spikes{1}(1));
    ND0start = round(StimOnset_spikes{2}(1)-10*60*30000);
    ND0end = round(StimOnset_spikes{2}(1));
    if ~isempty(curr)
        tmp1 = find(curr<ND3end);
        dat1 = curr(tmp1);
        if ~isempty(dat1)
            scs1 = (dat1(end)-dat1(1))/30000;
            scs1 = length(dat1)/scs1;
        else
            scs1 = 0;
        end
        tmp2 = find(curr>=ND0start);
        tmp22 = find(curr(tmp2)<ND0end);
        tmp2 = tmp2(tmp22);
        dat2 = curr(tmp2);
        if ~isempty(dat2)
            scs2 = (dat2(end)-dat2(1))/30000;
            scs2 = length(dat2)/scs2;
        else
            scs2 = 0;
        end
        approxFiringRatesspont = [approxFiringRatesspont;scs1 scs2];
    else
        approxFiringRatesspont = [approxFiringRatesspont;0 0];
    end

end

%% bursts
% bursts are at least 3 consecutive spikes with <8ms ISI
burstTimes = cell(length(allDATA),1);
for d = 1:length(allDATA)
    if mod(d,50) == 0
        disp([int2str(d),' done'])
    end
    eid = experimentID(d);
    curr = allDATA{d};
    StimOnset_spikes = expInfo{eid,3};
    ND3end = round(StimOnset_spikes{1}(end))+5*30000;
    ND0start = round(StimOnset_spikes{2}(1)-10*60*30000);
    ND0end = round(StimOnset_spikes{2}(end))+5*30000;
    if ~isempty(curr)
        tmp1 = find(curr<ND3end);
        dat1 = curr(tmp1);
        if ~isempty(dat1)
            D = diff(dat1/30);%in ms
            bstrt = find(D<8);
            D2 = diff(bstrt);
            indices = find(D2(1:end-1) == 1 & D2(2:end) == 1);
            % wrongindices = [];
            % burstlength = [];
            % for ii = 1:length(indices)-1
            %     tp = find(D2(indices(ii):end)>1);
            %     if ~isempty(tp)
            %         burstlength = [burstlength tp(1)];
            %         exc = indices(ii)+tp(1)-1;
            %         tp2 = find(indices(ii+1:end)<exc);
            %         if ~isempty(tp2)
            %             wrongindices = [wrongindices;indices(tp2+ii)];
            %         end
            %     else
            %         burstlength = [burstlength length(D2(indices(ii):end))];
            %     end
            % end
            %   if ~isempty(indices)
            %   tp = find(D2(indices(end):end)>1);
            % if ~isempty(tp)
            %     burstlength = [burstlength tp(1)];
            % else
            %     burstlength = [burstlength length(D2(indices(end):end))];
            % end
            % [indices,idnow] = setdiff(indices,wrongindices);
            % burstlength = burstlength(idnow);
            %   end
            % Preallocate arrays for burstlength and wrongindices
            burstlength = zeros(1, length(indices)); % Preallocate for speed
            wrongindices = false(size(indices)); % Use logical array for wrongindices

            % Loop through indices to compute burstlength and wrongindices
            for ii = 1:length(indices)
                % Find the first occurrence of D2 > 1 starting from indices(ii)
                tp = find(D2(indices(ii):end) > 1, 1);
                if ~isempty(tp)
                    burstlength(ii) = tp(1); % Store burst length
                    exc = indices(ii) + tp(1) - 1; % Compute exclusion threshold
                    % Mark indices that are less than exc as wrongindices
                    wrongindices(ii+1:end) = wrongindices(ii+1:end) | (indices(ii+1:end) < exc);
                else
                    burstlength(ii) = length(D2(indices(ii):end)); % Store remaining length
                end
            end

            % Handle the last index separately
            if ~isempty(indices)
                tp = find(D2(indices(end):end) > 1, 1);
                if ~isempty(tp)
                    burstlength(end) = tp(1);
                else
                    burstlength(end) = length(D2(indices(end):end));
                end
            end

            % Remove wrongindices from indices and burstlength
            indices = indices(~wrongindices);
            burstlength = burstlength(~wrongindices);
            burstTimes{d,1}=dat1(indices);
            burstTimes{d,3} =  (dat1(end)-dat1(1))/30000;
            burstTimes{d,5} = burstlength;
        end

        tmp1 = find(curr>=ND0start);
        tmp2 = find(curr(tmp1)<ND0end);
        dat1 = curr(tmp1(tmp2));
        if ~isempty(dat1)
            D = diff(dat1/30);%in ms
            bstrt = find(D<8);
            D2 = diff(bstrt);
            indices = find(D2(1:end-1) == 1 & D2(2:end) == 1);
            % wrongindices = [];
            % burstlength = [];
            % for ii = 1:length(indices)-1
            %     tp = find(D2(indices(ii):end)>1);
            %     if ~isempty(tp)
            %         burstlength = [burstlength tp(1)];
            %         exc = indices(ii)+tp(1)-1;
            %         tp2 = find(indices(ii+1:end)<exc);
            %         if ~isempty(tp2)
            %             wrongindices = [wrongindices;indices(tp2+ii)];
            %         end
            %     else
            %         burstlength = [burstlength length(D2(indices(ii):end))];
            %     end
            % end
            % if ~isempty(indices)
            % tp = find(D2(indices(end):end)>1);
            % if ~isempty(tp)
            %     burstlength = [burstlength tp(1)];
            % else
            %     burstlength = [burstlength length(D2(indices(end):end))];
            % end
            % [indices,idnow] = setdiff(indices,wrongindices);
            % burstlength = burstlength(idnow);
            % end
            % Preallocate arrays for burstlength and wrongindices
            burstlength = zeros(1, length(indices)); % Preallocate for speed
            wrongindices = false(size(indices)); % Use logical array for wrongindices

            % Loop through indices to compute burstlength and wrongindices
            for ii = 1:length(indices)
                % Find the first occurrence of D2 > 1 starting from indices(ii)
                tp = find(D2(indices(ii):end) > 1, 1);
                if ~isempty(tp)
                    burstlength(ii) = tp(1); % Store burst length
                    exc = indices(ii) + tp(1) - 1; % Compute exclusion threshold
                    % Mark indices that are less than exc as wrongindices
                    wrongindices(ii+1:end) = wrongindices(ii+1:end) | (indices(ii+1:end) < exc);
                else
                    burstlength(ii) = length(D2(indices(ii):end)); % Store remaining length
                end
            end

            % Handle the last index separately
            if ~isempty(indices)
                tp = find(D2(indices(end):end) > 1, 1);
                if ~isempty(tp)
                    burstlength(end) = tp(1);
                else
                    burstlength(end) = length(D2(indices(end):end));
                end
            end

            % Remove wrongindices from indices and burstlength
            indices = indices(~wrongindices);
            burstlength = burstlength(~wrongindices);
            burstTimes{d,2}=dat1(indices);
            burstTimes{d,4} =  (dat1(end)-dat1(1))/30000;
            burstTimes{d,6} =  burstlength;
        end

    end
end

NburstsperSec = []; BurstDur = [];
for b = 1:length(burstTimes)
    data = burstTimes{b,1};
    dur = burstTimes{b,3};
    if length(data)>0
        bps = length(data)/dur;
    else
        bps = 0;
    end
    nb = median(burstTimes{b,5});
    data = burstTimes{b,2};
    dur = burstTimes{b,4};
    if length(data)>0
        bps2 = length(data)/dur;
    else
        bps2 = 0;
    end
      nb2 = median(burstTimes{b,6});
    NburstsperSec = [NburstsperSec;bps bps2];
    BurstDur = [BurstDur; nb nb2];
end

%% bursts 2

col = 'rb';
areas = {'SCs','SCm','PAGd','RSPgc','RSPo','PAGl'};
gtype = {'KO','WT'};
figure
for g = 0:1
    tp = find(genotype2 == g);
    ids = experimentID(tp);
    uid = unique(ids);
    for i = 1:length(uid)
        tmp = find(ids==uid(i));
        tmp = tp(tmp);
        for b = 1:6
            tmp2 = find(brainarea2(tmp)==b);
            take = tmp(tmp2);
            subplot(4,6,b)
            nb = NburstsperSec(take,1);
            bd = BurstDur(take,1);
            scatter(nb,bd,col(g+1))
            hold on
             title(areas{b})
             axis([0 4 0 10])

             subplot(4,6,b+6)
            scatter(nb,bd,col(g+1))
            hold on
             title(areas{b})
             axis([0 1.5 0 10])

              subplot(4,6,b+12)
              if sum(~isnan(nb))>0
              c = cdfplot(nb);
              set(c,'color',col(g+1),'linestyle','-')
              end
              hold on
              if sum(~isnan(bd))>0
               c = cdfplot(bd);
              set(c,'color',col(g+1),'linestyle','--')
              end
        end
    end
end

%% bursts 3
uei = unique(experimentID);
KOcount =0;
WTcount = 0;
for u = 1:length(uei)
    tmp = find(experimentID==uei(u));
    tmp = tmp(1);
    if genotype2(tmp)==0
        KOcount = KOcount + 1;
        disp(u)
    else
        WTcount = WTcount + 1;
    end
end

col = 'rb';
areas = {'SCs','SCm','PAGd','RSPgc','RSPo','PAGl'};
gtype = {'KO','WT'};
figure
binSizeN = 0.005; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
SFglx = 30000;
steps = binSizeN*SFglx;

BURSTS_KO = [];
BURSTS_WT = [];
bcountKO = 0;
bcountWT = 0;
burstsPerSecKO = [];
burstsPerSecWT = [];
for g = 0:1
    tp = find(genotype2 == g);
    ids = experimentID(tp);
    uid = unique(ids);
    for i = 1:length(uid)
        eid = experimentID(uid(i));
        FR = [];
        StimOnset_spikes = expInfo{eid,3};
        ND3end = round(StimOnset_spikes{1}(end))+5*30000;
        ND0start = round(StimOnset_spikes{2}(1)-10*60*30000);
        ND0end = round(StimOnset_spikes{2}(end))+5*30000;
        edges = [1:steps:ND3end+1];
       

        cuids = find(ids==uid(i));
        for d = 1:length(cuids)
            curr = allDATA{tp(cuids(d))};

            if ~isempty(curr) && brainarea2(tp(cuids(d))) == 4
                tmp1 = find(curr<ND3end);
                dat1 = curr(tmp1);
                if ~isempty(dat1)
                    fr = histcounts(dat1,edges);
                    FR = [FR;fr];
                end
            end
        end
        FR = FR.*(1/binSizeN);

        FRb = zeros(size(FR,1),size(FR,2));
        tmp = find(FR>0.2);
        FRb(tmp) = 1;
        S = sum(FRb,1);
        B = find(S>=size(FRb,1)*0.15);

        for b = 1:length(B)
            if B(b)>1000 && B(b)<size(FR,2)-1000
                if g == 0
                    BURSTS_KO = [BURSTS_KO;mean(FR(:,B(b)-1000:B(b)+1000))];
                    
                else
                    BURSTS_WT = [BURSTS_WT;mean(FR(:,B(b)-1000:B(b)+1000))];

                end
            end

        end
        if g == 0
            bcountKO = bcountKO + length(B);
            burstsPerSecKO = [burstsPerSecKO;size(FR,2)/200/length(B)];
        else
            bcountWT = bcountWT + length(B);
            burstsPerSecWT = [burstsPerSecWT;size(FR,2)/200/length(B)];
        end
    end
end
    
%% correlations - very interesting
ND3 = 1;
binSizeN = 0.2; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
SFglx = 30000;
steps = binSizeN*SFglx;
%1=SCs, 2=SCm, 3=PAGd,4=RSPgc, 5=RSPo,6=PAGl

figure
eidB = experimentID(1);
tempcoll = [];

Rvals_all = []; Gtype_all = []; Pvals_all = [];
for d = 1:length(allDATA)
    eid = experimentID(d);
    if brainarea2(d)<10 % put to <10 if all
        curr = allDATA{d};
        StimOnset_spikes = expInfo{eid,3};
        ND3end = round(StimOnset_spikes{1}(1));
        ND0start = round(StimOnset_spikes{2}(1)-10*60*30000);
        ND0end = round(StimOnset_spikes{2}(1));
        if ND3 == 1
            tmp1 = find(curr<ND3end);
        else
            tmp1 = find(curr>ND0start);
            tmp2 = find(curr(tmp1)<ND0end);
            tmp1 = tmp1(tmp2);
        end
        dat1 = curr(tmp1);

        if ND3 == 1
            D = ND3end; % 30
        else
            dat1 = dat1-ND0start+1;
            D = ND0end-ND0start+1;
        end
        edges = [1:steps:D+1];
        fr = histcounts(dat1,edges);
        if eid == eidB
            tempcoll = [tempcoll;fr];
        else

            eidB = eid;
            if ~isempty(tempcoll)
                if size(tempcoll,1)>1
                    % return
                    [a,b] = corr(tempcoll');
                    R = []; P = [];
                    for aa = 1:size(a,1)
                        temp = a(aa,aa+1:end);
                        temp2 = b(aa,aa+1:end);
                        R = [R temp];
                        P = [P temp2];
                    end
                    % if genotype2(d-1)==1
                    %     scatter(P,R,5,'r')
                    % else
                    %     scatter(P,R,5,'k')
                    % end
                    % hold on

                    tmp  = find(P<0.05);
                    % Rvals = [Rvals R(tmp)];
                    % Gtype = [Gtype repmat(genotype2(d-1),1,length(tmp))];
                    Rvals_all = [Rvals_all R];
                    Gtype_all = [Gtype_all repmat(genotype2(d-1),1,length(R))];
                    Pvals_all = [Pvals_all P];
                end
            end
            tempcoll = fr;
        end
    end
end

subplot(1,3,1)
c = cdfplot(Rvals_all(find(Gtype_all==0)));
if ND3 == 1
    set(c,'color','r')
else
    set(c,'color','r','linestyle','--')
end
hold on
c = cdfplot(Rvals_all(find(Gtype_all==1)));
if ND3 == 1
    set(c,'color','k')
else
    set(c,'color','k','linestyle','--')
end
title('correlation of spontaneous activity between all neurons')
xlabel('R-value')
ylabel('proportion of comparisons')
p_value = permutation_test(Rvals_all(find(Gtype_all==0))', Rvals_all(find(Gtype_all==1))');
text(0.4,0.4,['p = ',num2str(p_value)])

subplot(1,3,2)
tmp = find(Pvals_all<0.05);
Rvals = Rvals_all(tmp); Gtype = Gtype_all(tmp);
c = cdfplot(Rvals(find(Gtype==0)));
if ND3 == 1
    set(c,'color','r')
else
    set(c,'color','r','linestyle','--')
end
hold on
c = cdfplot(Rvals(find(Gtype==1)));
if ND3 == 1
    set(c,'color','k')
else
    set(c,'color','k','linestyle','--')
end
title('correlation of spontaneous activity between correlated neurons (p<0.05)')
xlabel('R-value')
ylabel('proportion of comparisons')
p_value = permutation_test(Rvals(find(Gtype==0))', Rvals(find(Gtype==1))');
text(0.4,0.4,['p = ',num2str(p_value)])

subplot(1,3,3)
tmp = find(Pvals_all<0.01);
Rvals = Rvals_all(tmp); Gtype = Gtype_all(tmp);
c = cdfplot(Rvals(find(Gtype==0)));
if ND3 == 1
    set(c,'color','r')
else
    set(c,'color','r','linestyle','--')
end
hold on
c = cdfplot(Rvals(find(Gtype==1)));
if ND3 == 1
    set(c,'color','k')
else
    set(c,'color','k','linestyle','--')
end
title('correlation of spontaneous activity between correlated neurons (p<0.01)')
xlabel('R-value')
ylabel('proportion of comparisons')
p_value = permutation_test(Rvals(find(Gtype==0))', Rvals(find(Gtype==1))');
text(0.4,0.4,['p = ',num2str(p_value)])

%% connectivity - 1
addpath(genpath('C:\Users\katja\Downloads\github_repo (1)'))
% startup
%% connectivity - 2 - find experiments that have brain area of interest
bra = 4;%1=SCs, 2=SCm, 3=PAGd,4=RSPgc, 5=RSPo,6=PAGl
ueID = unique(experimentID);
ID2take = []; G2take = [];
for ei = 1:length(ueID)
    tmp = find(experimentID==ueID(ei));
    bra_now = brainarea2(tmp);
    tmp2 = find(bra_now==bra);
    if ~isempty(tmp2)
        ID2take = [ID2take;ueID(ei)];
        G2take = [G2take;genotype2(tmp(1))];%0 = KO, 1 = WT
    end
end
%% connectivity - 3
ND3 = 1;
binSizeN = 0.001; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
SFglx = 30000;
steps = binSizeN*SFglx;
%1=SCs, 2=SCm, 3=PAGd,4=RSPgc, 5=RSPo,6=PAGl

e2t = 1;

eidB = ID2take(e2t);
tempcoll = [];

Rvals_all = []; Gtype_all = []; Pvals_all = [];
for d = 1:length(allDATA)
    eid = experimentID(d);
    if brainarea2(d)==4 % put to <10 if all
        curr = allDATA{d};
        StimOnset_spikes = expInfo{eid,3};
        ND3end = round(StimOnset_spikes{1}(1));
        ND0start = round(StimOnset_spikes{2}(1)-10*60*30000);
        ND0end = round(StimOnset_spikes{2}(1));
        if ND3 == 1
            tmp1 = find(curr<ND3end);
        else
            tmp1 = find(curr>ND0start);
            tmp2 = find(curr(tmp1)<ND0end);
            tmp1 = tmp1(tmp2);
        end
        dat1 = curr(tmp1);

        if ND3 == 1
            D = ND3end; % 30
        else
            dat1 = dat1-ND0start+1;
            D = ND0end-ND0start+1;
        end
        edges = [1:steps:D+1];
        fr = histcounts(dat1,edges);
        if eid == eidB
            tempcoll = [tempcoll;fr];

        end

    end
end
%% PCR
ND3 = 1;
binSizeN = 0.2; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
SFglx = 30000;
steps = binSizeN*SFglx;
%1=SCs, 2=SCm, 3=PAGd,4=RSPgc, 5=RSPo,6=PAGl

figure
eidB = experimentID(1);
tempcoll = [];
SPONT = cell(length(eidB),1);
Rvals_all = []; Gtype_all = []; Pvals_all = [];
for d = 1:length(allDATA)
    eid = experimentID(d);
    if brainarea2(d)==4 % put to <10 if all
        curr = allDATA{d};
        StimOnset_spikes = expInfo{eid,3};
        ND3end = round(StimOnset_spikes{1}(1));
        ND0start = round(StimOnset_spikes{2}(1)-10*60*30000);
        ND0end = round(StimOnset_spikes{2}(1));
        if ND3 == 1
            tmp1 = find(curr<ND3end);
        else
            tmp1 = find(curr>ND0start);
            tmp2 = find(curr(tmp1)<ND0end);
            tmp1 = tmp1(tmp2);
        end
        dat1 = curr(tmp1);

        if ND3 == 1
            D = ND3end; % 30
        else
            dat1 = dat1-ND0start+1;
            D = ND0end-ND0start+1;
        end
        edges = [1:steps:D+1];
        fr = histcounts(dat1,edges);
        if eid == eidB
            tempcoll = [tempcoll;fr];
        else

            eidB = eid;

        
        SPONT{eid} = tempcoll;
        tempcoll = fr;
        end
    end

end

for s = 1:length(SPONT)
    if ~isempty(SPONT)
        data = SPONT{s};
        [coeff,score,latent] = pca(data);%col observations for row variables
        [s1,s2] = sort(score(:,1));
    end
end

%% plots 
datavar = NburstsperSec; %approxFiringRates %NburstsperSec %approxFiringRatesspont
docdf = 1;

bins = 0:0.01:0.8;%0:0.01:0.06 %0:0.01:5
xlab = 'bursts/sec';
% bins = 1:5:50;
% xlab = 'spikes/sec';

pbins = bins+diff(bins(1:2))/2; pbins = pbins(1:end-1);
areas = {'SCs','SCm','PAGd','RSPgc','RSPo','PAGl'};
gtype = {'KO','WT'};
figure
for g = 0:1
    tp = find(genotype2 == g);
    ids = experimentID(tp);
    uid = unique(ids);
    for i = 1:length(uid)
        tmp = find(ids==uid(i));
        tmp = tp(tmp);
        for b = 5
            tmp2 = find(brainarea2(tmp)==b);
            take = tmp(tmp2); 
            subplot(3,7,b)
            fr = datavar(take,1);
            hs = histcounts(fr,bins);
            data = hs;
            % bar(data./sum(data)')
            if ~isempty(fr)
                if g == 0
                    if docdf == 1
                    cdf = cdfplot(fr);
                    set(cdf,'color','r','linewidth',1)
                    hold on
                    else
                    plot(pbins,data./sum(data),'-r')
                    end
                else
                   if  docdf == 0
                    plot(pbins,data./sum(data),'-b')
                   else
                    cdf = cdfplot(fr);
                    set(cdf,'color','b','linewidth',1)
                    hold on
                   end
                end
            end
            
            hold on
            axis([0 max(bins) 0 1 ])
            xlabel(xlab)
            ylabel('% cells')
            title(areas{b})

            subplot(3,7,7+b)
            fr = datavar(take,2);
            hs = histcounts(fr,bins);
            data = hs;
            % bar(data./sum(data)')
            if ~isempty(fr)
                if g == 0
                     if docdf == 0
                    plot(pbins,data./sum(data),'-r')
                     else
                    cdf = cdfplot(fr);
                    set(cdf,'color','r','linewidth',1)
                     end
                else
                     if docdf == 0
                    plot(pbins,data./sum(data),'-b')
                     else
                    cdf = cdfplot(fr);
                    set(cdf,'color','b','linewidth',1)
                     end
                end
            end
            hold on
            axis([0 max(bins) 0 1 ])
            xlabel(xlab)
            ylabel('% cells')
            title(areas{b})
        end
    end
    for b = 5
        tmp2 = find(brainarea2(tp)==b);
        take = tp(tmp2);
        subplot(3,7,b)
        fr = datavar(take,1);
        hs = histcounts(fr,bins);
        data = hs;
        % bar(data./sum(data)')
        if g == 0
             if docdf == 0
            plot(pbins,data./sum(data),'-r','LineWidth',2)
             else
            cdf = cdfplot(fr);
            set(cdf,'color','r','linewidth',2)
             end
            hold on
        else
             if docdf == 0
            plot(pbins,data./sum(data),'-b','LineWidth',2)
             else
            cdf = cdfplot(fr);
            set(cdf,'color','b','linewidth',2)
             end
        end
        text(pbins(ceil(length(pbins)/2)),0.7+g*0.15,[gtype{g+1},'-',int2str(length(fr))])
        % hold on
        axis([0 max(bins) 0 1 ])
        xlabel(xlab)
        ylabel('% cells')
        title([areas{b},' - ND3'])

        subplot(3,7,b+14)
        if g == 0
             if docdf == 1
            cdf = cdfplot(fr);
            set(cdf,'color','r','linewidth',2)
             else
            plot(pbins,data./sum(data),'-r','LineWidth',2)
             end
        else
             if docdf == 1
            cdf = cdfplot(fr);
            set(cdf,'color','b','linewidth',2)
             else
            plot(pbins,data./sum(data),'-b','LineWidth',2)
             end
        end
        hold on
        axis([0 max(bins) 0 1 ])
        xlabel(xlab)
        ylabel('% cells')
        title(areas{b})


        subplot(3,7,7+b)
        fr = datavar(take,2);
        hs = histcounts(fr,bins);
        data = hs;
        % bar(data./sum(data)')
        if g == 0
             if docdf == 0
            plot(pbins,data./sum(data),'-r','LineWidth',2)
             else
            cdf = cdfplot(fr);
            set(cdf,'color','r','linewidth',2)
             end
        else
             if docdf == 0
            plot(pbins,data./sum(data),'-b','LineWidth',2)
             else
            cdf = cdfplot(fr);
            set(cdf,'color','b','linewidth',2)
             end
        end
        if g == 0 
                keepKOND0 = fr;
        else
keepWTND0 = fr;
        end
        hold on
        axis([0 max(bins) 0 1 ])
        text(pbins(ceil(length(pbins)/2)),0.7+g*0.15,[gtype{g+1},'-',int2str(length(fr))])
        xlabel(xlab)
        ylabel('% cells')
        title(areas{b})
        title([areas{b},' - ND0'])

        subplot(3,7,b+14)
        if g == 0
             if docdf == 0
            plot(pbins,data./sum(data),'-r','LineWidth',1)
             else
            cdf = cdfplot(fr);
            set(cdf,'color','r','linewidth',1)
             end
        else
             if docdf == 0
            plot(pbins,data./sum(data),'-b','LineWidth',1)
             else
            cdf = cdfplot(fr);
            set(cdf,'color','b','linewidth',1)
             end
        end
        hold on
        axis([0 max(bins) 0 1 ])
    xlabel(xlab)
    ylabel('% cells')
        title(areas{b})

    end
    axis([0 max(bins) 0 1 ])
    xlabel(xlab)
    ylabel('% cells')
    legend({'KO-ND3','KO-ND0','WT-ND3','WT-ND0'})
    title(areas{b})

end

%% --- activit plots cortex first 10min
binSizeN = 0.02; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
D = 30000*60*5; % 30
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];


collCortex = zeros(length(find(brainarea2==4)),length(edges)-1);
gtype = genotype2(find(brainarea2==4));
cnt = 0;
for d = 1:length(allDATA)
    if brainarea2(d)==4 %cortex
        cnt = cnt+1;
        times = allDATA{d};
        tmp = find(times<D);
        times = times(tmp);
        fr = histcounts(times,edges);
        collCortex(cnt,:) = fr;
    end
end
figure
for g = 0:1
    subplot(1,2,g+1)
    tmp = find(gtype==g);
    data = collCortex(tmp,:);
    S = sum(data,2);
    [s1,s2] = sort(S,'descend');
    tmp = find(s1>0);
    imagesc(data(s2(tmp),:),[0 5])
    set(gca,'colormap',flipud(gray))
end

%% looming responses
binSizeN = 0.02; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
D = 30000*5; % 30
prestim = 30000;
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];
D2 = 30000*12;%30000*12;
edges2 = [1:steps:D2+1];

ar2take = 6; %1=SCs, 2=SCm, 3=PAGd,4=RSPgc, 5=RSPo,6=PAGl
stim1 = 34;%31=loom, 34=dimm
stim2 = 315;
nd = 1;%1 = ND3, 2 = ND0
goodthr = 2;

LOOM = []; CHIRP = []; loomG = []; chirpG = [];
for d = 1:length(allDATA)
    eid = experimentID(d);
    if brainarea2(d)<ar2take+1 && brainarea2(d)>ar2take-1 %1=sSC, 2 = dSC, 3 = PAG, 4 = cortex
        curr = allDATA{d};
        StimOnset_spikes = expInfo{eid,3};
        stimTypes = expInfo{eid,2};
        for s = nd%:length(stimTypes)
            sts = find(stimTypes{nd}==stim1);%looming
            tmp = find(stimTypes{nd}==stim1+10);
            sts = [sts; tmp];
            for o = 1:length(sts)
                st = StimOnset_spikes{nd}(sts(o))-prestim;
                tmp = find(curr>=st);
                times = curr(tmp);
                times = times - st + 1;
                tmp = find(times<D);
                times = times(tmp);
                fr = histcounts(times,edges);
                LOOM = [LOOM;fr];
                loomG = [loomG;genotype2(d)];
            end
        end
        for s = 3
            if stim2<100
                stim2b = stim2 +10;
            else
                stim2b = stim2+100;
            end
            sts = find(stimTypes{s}==stim2);%looming
            tmp = find(stimTypes{s}==stim2b);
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
                chirpG = [chirpG;genotype2(d)];
            end

        end


    end
end

figure

col = 'rb';
for g = 0:1
    tmp = find(loomG==g);
    subplot(2,3,g+1)
    data = LOOM(tmp,:);
    preda = data(:,1:1/binSizeN-1);
    bck = mean(preda,2);
    st = std(preda,[],2);
    data = (data - repmat(bck,1,size(data,2)))./repmat(st,1,size(data,2));
    good = find(~isnan(data(:,1)));
    mx = max(data(good,1/binSizeN:2/binSizeN),[],2);
    good2 = find(mx>goodthr);
    good = good(good2);
    [s1,s2] = sort(mx(good2),'descend');
    imagesc(data(good(s2),:),[0 10])
    % colmapnew = cmocean('balance',120,'pivot',0);
    colormap(gca,flipud(gray))
    set(gca,'plotboxaspectratio',[1 1/300*length(good) 1])
    if g == 0
        title('KO')
    else
        title("WT")
    end
    subplot(2,3,3)
    plot(mean(data(good,:)),'-','color',col(g+1))
    hold on

    tmp = find(chirpG==g);
    subplot(2,3,g+1+3)
    data = CHIRP(tmp,:);
    preda = data(:,1:1/binSizeN-1);
    bck = mean(preda,2);
    st = std(preda,[],2);
    data = (data - repmat(bck,1,size(data,2)))./repmat(st,1,size(data,2));
    good = find(~isnan(data(:,1)));
    mx = max(data(good,1/binSizeN:2/binSizeN),[],2);
    good2 = find(mx>goodthr);
    good = good(good2);
    [s1,s2] = sort(mx(good2),'descend');
    imagesc(data(good(s2,:),:),[0 10])
    set(gca,'plotboxaspectratio',[1 1/300*length(good) 1])

    colmapnew = cmocean('balance',120,'pivot',0);
    colormap(gca,flipud(gray))
    subplot(2,3,6)
    plot(mean(data(good,:)),'-','color',col(g+1))
    hold on
end
%% single cell comparison
binSizeN = 0.02; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
D = 30000*5; % 30
prestim = 30000;
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];
D2 = 30000*12;
edges2 = [1:steps:D2+1];

ar2take =1; %1=SCs, 2=SCm, 3=PAGd,4=RSPgc, 5=RSPo,6=PAGl
stim1 = 31;
stim2 = 34;
nd = 1;%1 = ND3, 2 = ND0
goodthr = 2;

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
                    loomG = [loomG;genotype2(d)];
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
col = 'rb';
for g = 0:1
    subplot(3,3,1+g*3)
    curr = find(loomG==g);
    data = LOOM(curr,:);
    preda = data(:,1:1/binSizeN-1);
    bck = mean(preda,2);
    st = std(preda,[],2);
    data = (data - repmat(bck,1,size(data,2)))./repmat(st,1,size(data,2));
    tmp = find(data==inf); data(tmp) = NaN;
    good = find(~isnan(data(:,1)));
    mx = max(data(good,1/binSizeN:2/binSizeN),[],2);
    % good2 = find(mx>goodthr);
    % good = good(good2);
    % datal = data(good,:);
    datal = data;

    data = DIMM(curr,:);
    preda = data(:,1:1/binSizeN-1);
    bck = mean(preda,2);
    st = std(preda,[],2);
    data = (data - repmat(bck,1,size(data,2)))./repmat(st,1,size(data,2));
    tmp = find(data==inf); data(tmp) = NaN;
    mx2 = max(data(good,1/binSizeN:2/binSizeN),[],2);
    g1 = find(mx>goodthr);
    g2 = find(mx2>goodthr);
    good2 = unique([g1;g2]);
    good = good(good2);
    datad = data(good,:);
    datal = datal(good,:);

    plot(nanmean(datal),'-k')
    hold on
    plot(nanmean(datad),'-','color',[0.5 0.5 0.5])
    if g == 0
        title('KO')
    else
        title('WT')
    end

    subplot(3,3,7)
    plot(nanmean(datal),'-','color',col(g+1))
    hold on
    plot(nanmean(datad),'--','color',col(g+1))
    legend('KO loom','KO dimm','WT loom','WT dimm')

    subplot(3,3,2)
    mxl = max(datal(:,1/binSizeN:2/binSizeN),[],2);
    mxd = max(datad(:,1/binSizeN:2/binSizeN),[],2);
    scatter(mxl,mxd,5,col(g+1))
    hold on
    plot([0 50],[ 0 50],'-k')
    xlabel('max response loom')
    ylabel('max response dimm')
    axis([0 50 0 50])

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

    subplot(3,3,5)
    %    hs = histcounts(mxl,0:40);
    % plot(0.5:40,hs./sum(hs),'-','color',col(g+1))
    c = cdfplot(mxl);
    set(c,'color',col(g+1))
    hold on
    title('loom peak responses')
    xlabel('peak (z-score)')
    axis([0 40 0 1])
    text(20,0.4+g*0.1,['median = ',num2str(nanmedian(mxl))],'color',col(g+1))

    subplot(3,3,6)
    %    hs = histcounts(mxd,0:40);
    % plot(0.5:40,hs./sum(hs),'-','color',col(g+1))
    c = cdfplot(mxd);
    set(c,'color',col(g+1))
    hold on
    title('dimm peak responses')
    xlabel('peak (z-score)')
    axis([0 40 0 1])
    text(20,0.4+g*0.1,['median = ',num2str(nanmedian(mxd))],'Color',col(g+1))

    subplot(3,3,8)
    sxl = sum(datal(:,1/binSizeN:3/binSizeN),2);
    sxd = sum(datad(:,1/binSizeN:3/binSizeN),2);
    c = cdfplot(sxl);
    set(c,'color',col(g+1))
    hold on
    title('AUC looming')

    subplot(3,3,9)
    c = cdfplot(sxd);
    set(c,'color',col(g+1))
    hold on
    title('AUC dimming')
end

%% spontaneous running events
figure
areatodo = 2;
runthrsh = 20;

allSPIKE0 = []; allRUN0 = [];
allSPIKE3 = []; allRUN3 = [];
allnSPIKE0 = []; allnRUN0 = [];
allnSPIKE3 = []; allnRUN3 = [];
cellID0 = []; cellID3 = [];
cellID0n = []; cellID3n = [];
cellID0g = []; cellID3g = [];
cellID0ng = []; cellID3ng = [];
id = unique(experimentID);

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
        dtexp = date_exp(unts(1),:);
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

            RUN = []; SPIKE = []; cid = [];rid = [];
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
                end
            end

            RUN2 = []; SPIKE2 = []; cid2 = [];gid2 =[];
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
                end
            end

            if s == 1
                allSPIKE3 = [allSPIKE3;SPIKE]; allRUN3 = [allRUN3;RUN];
                cellID3 = [cellID3;cid];  cellID3n = [cellID3n;cid2];
                allnSPIKE3 = [allnSPIKE3;SPIKE2]; allnRUN3 = [allnRUN3;RUN2];
                cellID3g = [cellID3g;gid];cellID3ng = [cellID3ng;gid2];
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


uid0 = unique(cellID0);
gid0 = [];ngid0 = [];
for u = 1:length(uid0)
    tmp = find(cellID0==uid0(u));
    gid0 = [gid0; cellID0g(tmp(1))];
    data = allSPIKE0(tmp,:);
    M = nanmean(data,1);
    SPIKE0 = [SPIKE0;M];
    RUN0 = [RUN0;nanmean(allRUN0(tmp,:),1)];
    tmp = find(cellID0n==uid0(u));
    ngid0 = [ngid0; cellID0ng(tmp(1))];
    data = allnSPIKE0(tmp,:);
    M = nanmean(data,1);
    nSPIKE0 = [nSPIKE0;M];
    nRUN0 = [nRUN0;nanmean(allnRUN0(tmp,:),1)];

end
uid3 = unique(cellID3);
gid3 = []; ngid3 = [];
for u = 1:length(uid3)
    tmp = find(cellID3==uid3(u));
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
    tit = 'sSC';
elseif areatodo == 2
    tit = 'dSC';
elseif areatodo == 6
    tit = 'PAGl';
end

%plot for ND3 and ND0
for ndx = 0:1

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
     SP = SPIKE(gid==1,:);
      S = sum(SP(:,50:60),2);
      tmp = find(S>thrsh);
    h = histcounts(s00(tmp),0:0.5:5);
    % plot(0.25:0.5:4.75,h./sum(h),'-k')
    c = cdfplot(s00(tmp));
    set(c,'color','k')
    hold on
    % tmp = find(s33>thrsh);
     SP = SPIKE(gid==0,:);
      S = sum(SP(:,50:60),2);
      tmp = find(S>thrsh);
    h = histcounts(s33(tmp),0:0.5:5);
     c = cdfplot(s33(tmp));
    set(c,'color','r')
    % plot(0.25:0.5:4.75,h./sum(h),'-r')
     SP = SPIKE(ngid==1,:);
      S = sum(SP(:,50:60),2);
      tmp = find(S>thrsh);
    % tmp = find(ns00>thrsh);
    h = histcounts(ns00(tmp),0:0.5:5);
    % plot(0.25:0.5:4.75,h./sum(h),'--k')
     c = cdfplot(ns00(tmp));
    set(c,'color','k','linestyle','--')
        % tmp = find(ns33>thrsh);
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

    subplot(3,4,3)
    % tmp = find(s00>thrsh);
     SP = SPIKE(gid==1,:);
      S = sum(SP(:,50:60),2);
      tmp = find(S>thrsh);
    [x1,x2] = sort(s00(tmp),'descend');
    SP = SP(tmp,:);
    imagesc(SP(x2,:),[-0.5 2])
    colmapnew = cmocean('balance',120,'pivot',0);
    colormap(gca,colmapnew)
    hold on
    plot([50 50],[0.5 length(s00)+0.5],'-r')
    title([tit,' - WT'])

    subplot(3,4,9)
    [x1,x2] = sort(ns33,'descend');
    SP = nSPIKE(ngid==0,:);
    imagesc(SP(x2,:),[-0.5 2])
    colmapnew = cmocean('balance',120,'pivot',0);
    colormap(gca,colmapnew)
    hold on
    plot([50 50],[0.5 length(s33)+0.5],'-r')
    title([tit,' - KO-norun'])

    subplot(3,4,10)
    [x1,x2] = sort(ns00,'descend');
    SP = nSPIKE(ngid==1,:);
    imagesc(SP(x2,:),[-0.5 2])
    colmapnew = cmocean('balance',120,'pivot',0);
    colormap(gca,colmapnew)
    hold on
    plot([50 50],[0.5 length(s00)+0.5],'-k')
    title([tit,' - WT-norun'])

    subplot(3,4,7)
    ur0 = unique(allRUN(gid==1,:),'rows');
    ur3 = unique(allRUN(gid==0,:),'rows');
    plot(nanmean(ur0),'-k')
    hold on
    plot(nanmean(ur3),'-r')
    title('mean running speed')

    subplot(3,4,11)
    ur0 = unique(allnRUN(ngid==1,:),'rows');
    ur3 = unique(allnRUN(ngid==0,:),'rows');
    plot(nanmean(ur0),'-k')
    hold on
    plot(nanmean(ur3),'-r')
    title('mean running speed')

    %max speed before running / max. running speed
    subplot(3,4,8)
    % scatter(s00,r00,5,'c')
    % hold on
    % scatter(s33,r33,5,'k')
     % tmp = find(s00>thrsh);
     SP = SPIKE(gid==1,:);
      S = sum(SP(:,50:60),2);
      tmp = find(S>thrsh);
    h = histcounts(s00(tmp)./r00(tmp),-0.01:0.002:0.09);
    c = cdfplot(s00(tmp)./r00(tmp));
    set(c,'color','k')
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
    SP = SPIKE(gid==1,:);
    S = sum(SP(:,50:60),2);
     tmp = find(S>thrsh);
       S = sum(SP(tmp,40:50),2);
    c = cdfplot(S);
    set(c,'color','k')
    hold on
    SP = SPIKE(gid==0,:);
     S = sum(SP(:,50:60),2);
     tmp = find(S>thrsh);
       S = sum(SP(tmp,40:50),2);
    c = cdfplot(S);
    set(c,'color','r')
    SP = nSPIKE(ngid==1,:);
      S = sum(SP(:,50:60),2);
     tmp = find(S>thrsh);
       S = sum(SP(tmp,40:50),2);
    c = cdfplot(S);
    set(c,'color','k','linestyle','--')
    SP = nSPIKE(ngid==0,:);
     S = sum(SP(:,50:60),2);
     tmp = find(S>thrsh);
       S = sum(SP(tmp,40:50),2);
    c = cdfplot(S);
    set(c,'color','r','linestyle','--')
    title('AUC 1sec pre-run')

    subplot(3,4,5)
    SP = SPIKE(gid==1,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    SP = SP(tmp,:);
    RN = allRUN(gid==1,:);
    RN = RN(tmp,:);
    cof = [];
    for x = 1:size(SP,1)
        co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
        cof = [cof;co];
    end
    c = cdfplot(cof);
    set(c,'color','k')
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

     SP = nSPIKE(ngid==1,:);
    S = sum(SP(:,50:60),2);
    tmp = find(S>thrsh);
    SP = SP(tmp,:);
    RN = allnRUN(ngid==1,:);
    RN = RN(tmp,:);
    cof = [];
    for x = 1:size(SP,1)
        co = corr(SP(x,40:80)',RN(x,40:80)','type','spearman');
        cof = [cof;co];
    end
    c = cdfplot(cof);
    set(c,'color','k','linestyle','--')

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
%% elicited behavior
% plot peri-loom and peri-escape firing for trials with and without escape
binSizeN = 0.02; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
D = 30000*5; % 30
prestim = 30000;
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];
steps2 = binSizeN*SFnt;
edges2 = [1:steps2:D/SFglx*SFnt+1];

ar2take =2; %1=SCs, 2=SCm, 3=PAGd,4=RSPgc, 5=RSPo,6=PAGl
stim1 = 31; %31 is loom, 34 is dimm
nd = 1;%1 = ND3, 2 = ND0
goodthr = 2;%1 or 2
runthreshold = 20;
runthreshold2 = 10;%20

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

            tmp = find(frr(50:180)>7); %no running
            if isempty(tmp)
                co = 1; %no running
            else
                tmp = find(frr(50:180)>runthreshold);
                if ~isempty(tmp)
                    is_zero = (frr(50:180)>runthreshold-10);
                    zero_regions = bwlabel(is_zero);
                    region_lengths = regionprops(zero_regions, 'Area');
                    region_lengths = [region_lengths.Area];
                    tmp = find(region_lengths >= 25);
                end
                if ~isempty(tmp)
                    co = 2; %escape
                elseif ~isempty(find(frr(50:180)>runthreshold2))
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
figure
col = 'rk';
for g = 0:1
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
    MR = mean(datarun(:,50:100)');
    nomov = find(MR<7); %these are trials without run during first loom
    escprs = find(MR>=7);%these are the others

    plot(smooth(nanmean(datad(nomov,:)),5),'-m')
    hold on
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
r = corr(minusVis(j,1:150)',stim(1:150)','type','Spearman');
         else
        r = corr(minusVis(j,25:175)',stim(25:175)','type','Spearman');
         end
        Rvis = [Rvis;r];
         if stim1 == 33
r = corr(minusVis(j,1:150)',currRund(1:150)','type','Spearman');
         else
         r = corr(minusVis(j,25:175)',currRund(25:175)','type','Spearman');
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
    imagesc([unique(datarun(nomov,:),'rows');unique(datarun(escprs,:),'rows')],[0 100])
 colmapnew = cmocean('balance',120,'pivot',runthreshold);
    set(gca,'colormap',colmapnew)

    if g == 0
        subplot(4,4,6)
    else
 subplot(4,4,12)
    end
    imagesc([datad(escprs,:);datad(nomov,:);datal],[0 10])
    colmapnew = cmocean('balance',120,'pivot',0);
    set(gca,'colormap',colmapnew)
    hold on
    plot([0.5 size(datad,2)+0.5],[length(escprs)+0.5 length(escprs)+0.5],'-k')
    plot([0.5 size(datad,2)+0.5],[length(escprs)+length(nomov)+0.5 length(escprs)+length(nomov)+0.5],'-k')


%correlate with behavior vs visual
stim = zeros(1,size(datad,2));
% stim(50:75) = 1; stim(100:125) = 1;
stim(50:63) = 0:1/13:1; stim(64:75) = 1;
stim(100:113) = 0:1/13:1; stim(114:125) = 1;
subplot(4,4,13)
Rstill = [];
for j = 1:size(datal,1)
    r = corr(datal(j,25:175)',stim(25:175)','type','Spearman');
Rstill = [Rstill;r];
end
Rescp = [];
for j = 1:size(datad,1)
    r = corr(datad(j,25:175)',stim(25:175)','type','Spearman');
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
    r = corr(datal(j,25:175)',datarunLoom(j,25:175)','type','Spearman');
Rstillr = [Rstillr;r];
end
Rescpr = [];
for j = 1:size(datad,1)
    r = corr(datad(j,25:175)',datarun(j,25:175)','type','Spearman');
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

%Loom contains trials without movment
%None contains trials with any movement>threshold2
% figure
% col = 'rk';
% for g = 0:1
%     subplot(4,4,1+g*3)
%     % no escape and no running
%     curr = find(loomG==g);
%     data = LOOM(curr,:);
%     IDloom = loomID(curr,:);
%      rundataLoom = RUNloom(curr,:);
%     preda = data(:,1:1/binSizeN-1);
%     bck = mean(preda,2);
%     st = std(preda,[],2);
%     data = (data - repmat(bck,1,size(data,2)))./repmat(st,1,size(data,2));
%     tmp = find(data==inf); data(tmp) = NaN;
%     good = find(~isnan(data(:,1)));
%     mx = max(data(good,1/binSizeN:2/binSizeN),[],2);
%     good2 = find(mx>goodthr);
%     good = good(good2);
%     datal = data(good,:);
%     IDloom = IDloom(good,:);
%      datarunLoom = rundataLoom(good,:);
% 
%     curr = find(noneG==g);
%     data = NONE(curr,:);
%     rundata = RUNnone(curr,:);
%      IDdimm = noneID(curr,:);
%     preda = data(:,1:1/binSizeN-1);
%     bck = mean(preda,2);
%     st = std(preda,[],2);
%     data = (data - repmat(bck,1,size(data,2)))./repmat(st,1,size(data,2));
%     tmp = find(data==inf); data(tmp) = NaN;
%     good = find(~isnan(data(:,1)));
%     mx2 = max(data(good,1/binSizeN:2/binSizeN),[],2);
%     good2 = find(mx2>goodthr);
%     good = good(good2);
%     datad = data(good,:);
%     datarun = rundata(good,:);
%     IDdimm = IDdimm(good,:);
%     MR = mean(datarun(:,50:100)');
%     nomov = find(MR<7); %these are trials without run during first loom
%     escprs = find(MR>=7);%these are the others
% 
%     plot(smooth(nanmean(datad(nomov,:)),5),'-m')
%     hold on
%     plot(smooth(nanmean(datad(escprs,:)),5),'-g')
%     plot(smooth(nanmean(datal),5),'-','color','k')
%     legend('later escape','escape during first loom','no movement')
%     if g == 0
%         title('KO')
%     else
%         title('WT')
%     end
% 
%     subplot(4,4,7)
%     plot(smooth(nanmean(datal),5),'--','color',col(g+1))%no escape
%     hold on
%     plot(smooth(nanmean(datad),5),'-','color',col(g+1))%with escape
%     legend('KO no escape','KO all escape','WT no escape','WT all escape')
% 
%     subplot(4,4,2) 
%     mxl = max(datal(:,1/binSizeN:2/binSizeN),[],2);
%     mxd = max(datad(:,1/binSizeN:2/binSizeN),[],2);
%     take = intersect(IDloom,IDdimm); %find cells that experienced both types of events
%     mxl2 = []; mxd2 = [];
%     for t = 1:length(take)
%         tmp = find(IDloom==take(t));
%         tmp2 = find(IDdimm==take(t));
%         mxl2 = [mxl2;nanmedian(mxl(tmp)) ];
%          mxd2 = [mxd2;nanmedian(mxd(tmp2)) ];
%     end
%     scatter(mxl2,mxd2,5,col(g+1))
%     hold on
%     plot([0 50],[ 0 50],'-k')
%     xlabel('max response no escape')
%     ylabel('max response escape')
%     axis([0 50 0 50])
%     title('only neurons that experienced & fired during both')
% 
%     subplot(4,4,3)
%     if ~isempty(mxl2)
%     pidx = (mxl2-mxd2)./(mxl2+mxd2);
%     c = cdfplot(pidx);
%     set(c,'color',col(g+1))
%     hold on
%     xlabel('pref. index (none-escp)/(none+escp)')
%     hold on
%     plot([0 0],[0 1],'-k')
%     axis([-1 1 0 1])
%     end
% 
%      mxl = max(datal(:,1/binSizeN:2/binSizeN),[],2);
%     mxd = max(datad(:,1/binSizeN:2/binSizeN),[],2);
% 
% 
%   subplot(4,4,5)
% 
% 
%     c = cdfplot(mxl);
%     set(c,'color','k')
%     if g==1
%         set(c,'linestyle','--')
%     end
%     hold on
%     if ~isempty(mxd) && ~isempty(escprs)
%      c = cdfplot(mxd(escprs));
%       set(c,'color','g')
%        if g==1
%         set(c,'linestyle','--')
%     end
%       if ~isempty(nomov)
%       c = cdfplot(mxd(nomov));
%       set(c,'color','m')
%        if g==1
%         set(c,'linestyle','--')
%     end
%       end
%     end
%     title(' peak responses')
%     xlabel('peak (z-score)')
%     axis([0 40 0 1])
% 
%   % subplot(4,3,5)
%  %    c = cdfplot(mxl);
%  %    set(c,'linestyle','--','color',col(g+1))
%  %    hold on
%  %    if ~isempty(mxd)
%  %     c = cdfplot(mxd);
%  %    set(c,'linestyle','-','color',col(g+1))
%  %     else
%  %        plot([0 0],[0 0],'-','color',col(g+1))
%  %    end
%  %    title(' peak responses')
%  %    xlabel('peak (z-score)')
%  %    axis([0 40 0 1])
%  %    text(20,0.4+g*0.1,['median = ',num2str(nanmedian(mxl))],'color',col(g+1))
%  % text(20,0.1+g*0.1,['median = ',num2str(nanmedian(mxd))],'Color',col(g+1))
%  %  legend('KO no escape','KO escape','WT no escape','WT escape')
% 
%     subplot(4,4,8)
%     sxl = sum(datal(:,1/binSizeN:3/binSizeN),2);
%     sxd = sum(datad(:,1/binSizeN:3/binSizeN),2);
%     c = cdfplot(sxl);
%     set(c,'linestyle','--','color',col(g+1))
%     hold on
%     if ~isempty(sxd)
%     c = cdfplot(sxd);
%     else
%         plot([0 0],[0 0],'-','color',col(g+1))
%     end
%     set(c,'color',col(g+1))
%     title('AUC ')
%     legend('KO no escape','KO escape','WT no escape','WT escape')
% 
% 
%     subplot(4,4,10+g)
%     imagesc([unique(datarun(nomov,:),'rows');unique(datarun(escprs,:),'rows')],[0 100])
%  colmapnew = cmocean('balance',120,'pivot',runthreshold2);
%     set(gca,'colormap',colmapnew)
% 
%     if g == 0
%         subplot(4,4,6)
%     else
%  subplot(4,4,12)
%     end
%     imagesc([datad(escprs,:);datad(nomov,:);datal],[0 10])
%     colmapnew = cmocean('balance',120,'pivot',0);
%     set(gca,'colormap',colmapnew)
%     hold on
%     plot([0.5 size(datad,2)+0.5],[length(escprs)+0.5 length(escprs)+0.5],'-k')
%     plot([0.5 size(datad,2)+0.5],[length(escprs)+length(nomov)+0.5 length(escprs)+length(nomov)+0.5],'-k')
% 
% 
% %correlate with behavior vs visual
% stim = zeros(1,size(datad,2));
% stim(50:75) = 1; stim(100:125) = 1;
% subplot(4,4,13)
% Rstill = [];
% for j = 1:size(datal,1)
%     r = corr(datal(j,25:175)',stim(25:175)','type','Spearman');
% Rstill = [Rstill;r];
% end
% Rescp = [];
% for j = 1:size(datad,1)
%     r = corr(datad(j,25:175)',stim(25:175)','type','Spearman');
% Rescp = [Rescp;r];
% end
% 
% c = cdfplot(Rstill);
% set(c,'linestyle','--','color',col(g+1))
% hold on
% if ~isempty(Rescp)
% c = cdfplot(Rescp);
% set(c,'linestyle','-','color',col(g+1))
% end
% xlabel('correlation')
% title('visual')
% 
% subplot(4,4,14)
% Rstillr = [];
% for j = 1:size(datal,1)
%     r = corr(datal(j,25:175)',datarunLoom(j,25:175)','type','Spearman');
% Rstillr = [Rstillr;r];
% end
% Rescpr = [];
% for j = 1:size(datad,1)
%     r = corr(datad(j,25:175)',datarun(j,25:175)','type','Spearman');
% Rescpr = [Rescpr;r];
% end
% c = cdfplot(Rstillr);
% set(c,'linestyle','--','color',col(g+1))
% hold on
% if ~isempty(Rescpr)
% c = cdfplot(Rescpr);
% end
% set(c,'linestyle','-','color',col(g+1))
% xlabel('correlation')
% title('running')
% 
% subplot(4,4,15)
% scatter(Rstill,Rstillr,5,col(g+1))
% hold on
% plot([0 0],[-0.6 0.6],'-k')
% plot([-0.6 0.6],[0 0],'-k')
% xlabel('visual')
% ylabel('running')
% title('no run trials')
% 
% subplot(4,4,16)
% scatter(Rescp,Rescpr,5,col(g+1))
% hold on
% plot([0 0],[-0.6 0.6],'-k')
% plot([-0.6 0.6],[0 0],'-k')
% xlabel('visual')
% ylabel('running')
% title('run trials')
% 
% end
% 

%% only without behavior
% plot peri-loom and peri-escape firing for trials with and without escape
binSizeN = 0.02; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
D = 30000*5; % 30
prestim = 30000;
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];
steps2 = binSizeN*SFnt;
edges2 = [1:steps2:D/SFglx*SFnt+1];

ar2take =6; %1=SCs, 2=SCm, 3=PAGd,4=RSPgc, 5=RSPo,6=PAGl
stim1 = 34; %31 is loom, 34 is dimm
nd = 1;%1 = ND3, 2 = ND0
goodthr = 2;%1 or 2
runthreshold = 20;
runthreshold2 = 10;%20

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

            tmp = find(frr(50:180)>7); %no running
            if isempty(tmp)
                co = 1; %no running
           
                LOOM = [LOOM;fr];
                loomG = [loomG;genotype2(d)];
                RUNloom = [RUNloom;frr];
                loomID = [loomID;d];
           
            end
        end


    end
end

%Loom contains trials without movment
%Dimm contains trials with escape
figure
col = 'rk';
for g = 0:1
    subplot(2,3,1)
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

    plot(smooth(nanmean(datal),5),'-','color',col(g+1))
    hold on
   axis([0 250 -0.5 2.5])
   set(gca,'xtick',[0:50:250],'xticklabel',-1:1:4)
   xlabel('seconds')
   ylabel('z-score')

    % subplot(4,4,2) 
    mxl = max(datal(:,1/binSizeN:2/binSizeN),[],2);
   
   
 
  subplot(2,3,2)

   
    c = cdfplot(mxl);
    [s1,s2] = sort(mxl,'descend');
    set(c,'color',col(g+1))
   hold on
    title(' peak responses')
    xlabel('peak (z-score)')
    axis([0 40 0 1])
    if g == 0
        peakko = mxl;
    else
        peakwt = mxl;
    [h,p] = kstest2(peakko,peakwt)
     text(20,0.5,num2str(p))
    end
  
 
    subplot(2,3,3)
    sxl = sum(datal(:,1/binSizeN:3/binSizeN),2);
    c = cdfplot(sxl);
    set(c,'color',col(g+1))
    hold on
  
    title('AUC ')
      if g == 0
        aucko = sxl;
    else
        aucwt = sxl;
    [h,p] = kstest2(aucko,aucwt)
    text(500,0.5,num2str(p))
      end
      




    if g == 0
        subplot(2,3,4)
    else
 subplot(2,3,5)
    end
    imagesc(datal(s2,:),[0 10])
    colmapnew = cmocean('balance',120,'pivot',0);
    set(gca,'colormap',flipud(gray))
   set(gca,'xtick',[0:50:250],'xticklabel',-1:1:4)
   xlabel('seconds')
   ylabel('responses (neurons x repetitions)')
end

%% all behaviors
% plot peri-loom and peri-escape firing for trials with and without escape
binSizeN = 0.02; %in s; 0.1 is good for plots, 0.02 for analysis of response properties
D = 30000*5; % 30
prestim = 30000;
SFglx = 30000;
steps = binSizeN*SFglx;
edges = [1:steps:D+1];
steps2 = binSizeN*SFnt;
edges2 = [1:steps2:D/SFglx*SFnt+1];

ar2take =1; %1=SCs, 2=SCm, 3=PAGd,4=RSPgc, 5=RSPo,6=PAGl
stim1 = 34; %31 is loom, 34 is dimm
nd = 1;%1 = ND3, 2 = ND0
goodthr = 2;%1 or 2
runthreshold = 20;
runthreshold2 = 10;%20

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

         
           
                LOOM = [LOOM;fr];
                loomG = [loomG;genotype2(d)];
                RUNloom = [RUNloom;frr];
                loomID = [loomID;d];
           
           
        end


    end
end

%Loom contains trials without movment
%Dimm contains trials with escape
figure
col = 'rk';
for g = 0:1
    subplot(2,3,1)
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

    plot(smooth(nanmean(datal),5),'-','color',col(g+1))
    hold on
    % plot(smooth(nanmean(datal),5)-smooth(nanstd(datal),5)./size(datal,1),'--','color',col(g+1))
       % plot(smooth(nanmean(datal),5)+smooth(nanstd(datal),5)./size(datal,1),'--','color',col(g+1))
    axis([0 250 -0.5 2.5])
   set(gca,'xtick',[0:50:250],'xticklabel',-1:1:4)
   xlabel('seconds')
   ylabel('z-score')

    % subplot(4,4,2) 
    mxl = max(datal(:,1/binSizeN:2/binSizeN),[],2);
   
   
 
  subplot(2,3,2)

   
    c = cdfplot(mxl);
    [s1,s2] = sort(mxl,'descend');
    set(c,'color',col(g+1))
   hold on
    title(' peak responses')
    xlabel('peak (z-score)')
    axis([0 40 0 1])
    if g == 0
        peakko = mxl;
    else
        peakwt = mxl;
    [h,p] = kstest2(peakko,peakwt)
     text(20,0.5,num2str(p))
    end
  
 
    subplot(2,3,3)
    sxl = sum(datal(:,1/binSizeN:3/binSizeN),2);
    c = cdfplot(sxl);
    set(c,'color',col(g+1))
    hold on
     axis([-100 600 0 1])
  
    title('AUC ')
      if g == 0
        aucko = sxl;
    else
        aucwt = sxl;
    [h,p] = kstest2(aucko,aucwt)
    text(500,0.5,num2str(p))
      end
      




    if g == 0
        subplot(2,3,4)
    else
 subplot(2,3,5)
    end
    imagesc(datal(s2,:),[0 10])
    colmapnew = cmocean('balance',120,'pivot',0);
    set(gca,'colormap',flipud(gray))
   set(gca,'xtick',[0:50:250],'xticklabel',-1:1:4)
   xlabel('seconds')
   ylabel('responses (neurons x repetitions)')
end

%% DO BRAMS GLM
