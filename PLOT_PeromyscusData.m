%% Behaviour Data - Simple Analysing WT Data Lorenza
clear
close all
clc
%% To adjust
currentuser = 'Katja';

loaddata = 1;
loadname = 'FirstBatchPero_Giusy_11Aug25';
ROIcheck = 0;

switch currentuser
    case 'Katja'
        pathCode = 'C:\Users\katja\SISSA\Reinhard Lab - Documents\LabCode';
        pathData = 'N:\Data';
        pathLoad = 'N:\Projects\Peromyscus';
        stimstart = 1801;%frame where stimulus started
        framerate = 60;
        pix2cm = (1276+576)/(87.5+34);
end

bodyparts = ["leftEar","rightEar","head","nose","neck","center","tailbase","tail","frontLeft","frontRight","backLeft","backRight"];

% --- load the data ---
addpath(genpath(pathCode))
vrs = whos('-file',fullfile(pathLoad,loadname));
load(fullfile(pathLoad,loadname))
disp(['loaded your data from ',fullfile(pathLoad,loadname)])
disp(' ')
disp('you have the following variables:')
coll = [];
for v = 1:length(vrs)
    disp(['   ',vrs(v).name])
end

%% (0) ROI check


ROIdimL = [0,650;0,570];
ROIdimR = [1270-650,1250;0,570];
ROIdimCricket = [0,1270;0,285];

disp(' ')
if ROIcheck == 1
    [tk,findStimuliVars] = helper_findFilesForROIcheck(vrs);
    if tk >0
        fl = vrs(findStimuliVars(tk)).name;
        tp1 = regexp(fl,'_');
        tp2 = regexp(fl,'allStimuli');
        Xname = [fl(tp1+1:tp2-1) 'X' fl(tp2:end)];
        Yname = [fl(tp1+1:tp2-1) 'Y' fl(tp2:end)];
        eval(['Xdata = ',Xname,';']);
        eval(['Ydata = ',Yname,';']);
        eval(['Tdata = ',fl,';']);

        [notInROI,InROI] = helper_checkIfAnimalWasInROI(Tdata,Xdata,Ydata,ROIdimL,ROIdimR,ROIdimCricket,stimstart,framerate);

        if ~isempty(notInROI)
            excl = input('do you want to remove these sessions from the data set?');
            if excl == 1
                for f = 1:length(findStimuliVars)%these are the table files
                    now = vrs(findStimuliVars(f)).name;
                    tp1 = regexp(fl,'_');
                    tp2 = regexp(fl,'allStimuli');
                    Xname = [fl(tp1+1:tp2-1) 'X' fl(tp2:end)];
                    Yname = [fl(tp1+1:tp2-1) 'Y' fl(tp2:end)];
                    eval(['nowtable=',now,';'])
                    % nowtable = table2cell(nowtable);
                    InROInow = [];
                    for ir = 1:length(InROI)
                        findthis = table2cell(Tdata(InROI(ir),:));
                        tocheck = 1:size(nowtable,1);
                        prm = 0;
                        while length(tocheck)>1 && prm<length(findthis)
                            prm = prm+1;
                            if isnumeric(findthis{prm})
                                tmp = find(nowtable{tocheck,prm} == findthis{prm});
                            elseif ischar(findthis{prm})
                                tmp = find(strcmp(nowtable{tocheck,prm}, findthis{prm}));
                            end
                            tocheck = tocheck(tmp);
                            if isempty(tocheck)
                                return
                            end
                        end
                        InROInow = [InROInow;tocheck];
                    end
                    eval([Xname,'=',Xname,'(InROInow,:);']);
                    eval([Yname,'=',Yname,'(InROInow,:);']);
                    eval([now,'=',now,'(InROInow,:);'])
                end
                sv = input('Done excluding. Do you want to save this curated data?');
                if sv == 1
                    sv2 = input('Do you want to overwrite your original file (=0) or save a new version (=1)?');
                    if sv2 == 0
                        fullsave = fullfile(pathLoad,loadname);
                        delete(fullsave)
                        for i = 1:numel(vrs)
                            if i == 1
                                eval(['save(fullsave, ''' vrs(i).nam ''')']);
                            else
                                eval(['save(fullsave, ''' vrs(i).nam ''', ''-append'')']);
                            end
                        end
                    else
                        existing = dir(fullfile(pathLoad,[loadname,'*']));
                        newversion = length(existing)+1;
                        fullsave = fullfile(pathLoad,[loadname,'_',int2str(newversion)]);
                        for i = 1:numel(vrs)
                            if i == 1
                                eval(['save(fullsave, ''' vrs(i).name ''')']);
                            else
                                eval(['save(fullsave, ''' vrs(i).name ''', ''-append'')']);
                            end
                        end
                    end
                end

            end
        end
    end
end

%% (2) calculate speed for all variables
smoothingfactor = 5; %window in frames

done = []; cnt = 0;
stimfiles = cell(1,1);
for t = 1:length(vrs)
    if isempty(find(done==t))

        if ~isempty(regexp(vrs(t).name,'corr')) && isempty(regexp(vrs(t).name,'table_'))
            if ~isempty(regexp(vrs(t).name,'X'))
                namenow = vrs(t).name;
                tmp = regexp(namenow,'X');
                tester = lower(namenow(5:tmp-1));
                if ~isempty(cell2mat(regexp(bodyparts,tester)))
                    cnt = cnt+1;
                    tmp = regexp(vrs(t).name,'X');
                    ytmp = vrs(t).name; ytmp(tmp) = 'Y';
                    found = 0; t2 = 0;
                    while found == 0
                        t2 = t2+1;
                        if ~isempty(regexp(vrs(t2).name,ytmp))
                            found = 1;
                        end
                    end
                    done = [done;t;t2];
                    Xname = vrs(t).name;
                    Yname = ytmp;
                    Vname = [ytmp(1:tmp-1) ytmp(tmp+1:end)];
                    eval(['Xdata = ',Xname,';']);
                    eval(['Ydata = ',Yname,';']);

                    for v = 1:size(Xdata,1)
                        Xdata(v,:) = smooth(Xdata(v,:),smoothingfactor);
                        Ydata(v,:) = smooth(Ydata(v,:),smoothingfactor);
                    end

                    velocity = sqrt(diff(Xdata').^2 + diff(Ydata').^2);
                    if size(velocity,1)>size(velocity,2)
                        velocity = velocity';
                    end
                    s_velocity = [];
                    for v = 1:size(velocity,1)
                        now = velocity(v,:);
                        snow = smooth(now,smoothingfactor);
                        s_velocity = [s_velocity;snow'];
                    end
                    s_velocity = s_velocity./pix2cm.*framerate;%in cm/s
                    s_velocity = velocity./pix2cm.*framerate;%in cm/s

                    stimfiles{cnt,1} = Vname;
                    eval([Vname '= s_velocity;']);
                    eval([Xname '=Xdata ;']);
                    eval([Yname '=Ydata ;']);
                end
            end
        end
    end
end
disp(' ')
disp('done calculating speed. you find them in variables such as e.g. corrCenterallStimulibottom')
%% (3) calculate distance to shelter for all variables
done = []; cnt = 0;
XborderL = 1100; XborderR = 350;
Yborder = 550;
takestandard = 1;



for t = 1:length(vrs)
    if isempty(find(done==t))
        if ~isempty(regexp(vrs(t).name,'corr')) && isempty(regexp(vrs(t).name,'table_'))
            if ~isempty(regexp(vrs(t).name,'X'))
                namenow = vrs(t).name;
                tmp = regexp(namenow,'X');
                tester = lower(namenow(5:tmp-1));
                if ~isempty(cell2mat(regexp(bodyparts,tester)))
                    cnt = cnt+1;
                    undrscr = regexp(vrs(t).name,'X');
                    ytmp = vrs(t).name; ytmp(undrscr) = 'Y';
                    found = 0; t2 = 0;
                    while found == 0
                        t2 = t2+1;
                        if ~isempty(regexp(vrs(t2).name,ytmp))
                            found = 1;
                        end
                    end
                    done = [done;t;t2];
                    Xname = vrs(t).name;
                    Yname = ytmp;
                    Vname = [ytmp(1:undrscr-1) ytmp(undrscr+1:end),'_dist'];
                    Tname = ['table_',ytmp(1:undrscr-1) ytmp(undrscr+1:end)];
                    eval(['Xdata = ',Xname,';']);
                    eval(['Ydata = ',Yname,';']);
                    eval(['Tdata = ',Tname,';']);

                    shelterName = ['corrShelter',Xname(undrscr:end)];
                    shelterNameY = ['corrShelter',Yname(undrscr:end)];
                    eval(['shelterDataX=',shelterName,';'])
                    eval(['shelterDataY=',shelterNameY,';'])

                    DIST = [];
                    for xx = 1:size(Xdata,1)
                        findthis = table2cell(Tdata(xx,:));
                        pos = findthis{8};

                        if exist(shelterName,'var') && takestandard == 0

                            now = ['table_','corrShelter',Xname(undrscr+1:end)];
                            eval(['nowtable=',now,';'])
                            tocheck = 1:size(nowtable,1);
                            prm = 0;
                            while length(tocheck)>1 && prm<length(findthis)
                                prm = prm+1;
                                if isnumeric(findthis{prm})
                                    tmp = find(nowtable{tocheck,prm} == findthis{prm});
                                elseif ischar(findthis{prm})
                                    tmp = find(strcmp(nowtable{tocheck,prm}, findthis{prm}));
                                end
                                tocheck = tocheck(tmp);
                                if isempty(tocheck)
                                    break
                                end
                            end
                            if ~isempty(tocheck)
                                ShelterX = shelterDataX(tocheck,:);
                                ShelterY = shelterDataY(tocheck,:);
                            else
                                switch pos
                                    case 'Left'
                                        ShelterX = repmat(XborderL,1,size(Xdata,2));
                                    case 'Right'
                                        ShelterX = repmat(XborderR,1,size(Xdata,2));
                                end
                                ShelterY = repmat(Yborder,1,size(Xdata,2));

                            end

                        else
                            switch pos
                                case 'Left'
                                    ShelterX = repmat(XborderL,1,size(Xdata,2));
                                case 'Right'
                                    ShelterX = repmat(XborderR,1,size(Xdata,2));
                            end
                            ShelterY = repmat(Yborder,1,size(Xdata,2));
                        end

                        dist = sqrt(sum(([ShelterX' ShelterY']-[Xdata(xx,:)' Ydata(xx,:)']).^2,2));

                        DIST = [DIST;dist'];
                    end


                    eval([Vname '= DIST;']);
                end
            end
        end
    end
end
disp('done calculating distance to shelter. you find them in variables such as e.g. corrCenterallStimubottom_dist')

%% define some color maps
col = othercolor('PRGn10',100);
col2 = othercolor('Greens8',901);
col3 = othercolor('PRGn3',5);
col3 = [0.3 0.3 0.3;0.3 0.3 0.3;col3;0.3 0.3 0.3;0.3 0.3 0.3];
col6 = othercolor('Blues8',100); col6 = flipud(col6);

%%
animalID = table2array(table_corrCenterallStimulibottom(:,1));
species = table2array(table_corrCenterallStimulibottom(:,12));
stim = table2array(table_corrCenterallStimulibottom(:,4));
speciesID = zeros(length(species),1);
tmp = ismember(species,'BW');
speciesID(tmp) = 1;
tmp = ismember(species,'PO');
speciesID(tmp) = 2;
uA = unique(animalID);
stypes = {'looming','loom5','loomslow2','loomslow5','tone2'};
specnames = {'BW','PO'};
col2 = othercolor('Greens8',901);
figure

for l = 1:length(stypes)
    alldataB = [];
    alldataP =[];
    for a = 1:length(uA)
        currid = find(animalID == uA(a));
        tmp = find(ismember(stim(currid),stypes{l}));
        tmp = tmp(1);

        if speciesID(currid(tmp))==1
            subplot(5,2,l*2-1)
        else
            subplot(5,2,l*2)
        end
        data = corrCenterallStimulibottom_dist(currid(tmp),1500:2400);
        X = corrCenterXallStimulibottom(currid(tmp),1500:2400);
        Y = corrCenterYallStimulibottom(currid(tmp),1500:2400);
        tst = find(data>200);
        % if ~isempty(tst)
        %     return
        % end
        % for d = 1:length(tst)
        %     data(tst(d)) = data(tst(d)-1);
        % end
        if speciesID(currid(tmp))==1
            alldataB = [alldataB;data];
        else
            alldataP = [alldataP;data];
        end
        plot(data)
        % scatter(X,Y,5,col2)
        hold on

    end
    subplot(5,2,l*2-1)
    title([stypes{l},' - BW'])
    % plot(mean(alldataB),'-k','linewidth',2)
    plot([300 300],[ 0 180],'-k')
    if l ==1
        D = 60;
        N = 2;
    elseif l == 2
        D = 60;
        N = 5;
    elseif l == 3
        D = 120;
        N = 2;
    elseif l == 4
        D = 120;
        N = 5;
    end
    if l<5
        for n = 1:N-1
            plot([300+n*D 300+n*D],[0 160],'--k')
        end
    end

    subplot(5,2,l*2)
    title([stypes{l},' - PO'])
    % plot(mean(alldataP),'-k','linewidth',2)
    plot([300 300],[ 0 180],'-k')
    if l<5
        for n = 1:N-1
            plot([300+n*D 300+n*D],[0 160],'--k')
        end
    end
end

%% plots for Carmen
animalIDstim = table2array(table_corrCenterallStimulibottom(:,1));
animalIDspont = table2array(table_corrCenterSpontbottom(:,1));
take = [175 176];
for t = 1:length(take)
    id1 = find(animalIDstim==take(t));
    id2 = find(animalIDspont==take(t));

    dataX = corrCenterXallStimulibottom(id1,:);
    dataY = corrCenterYallStimulibottom(id1,:);
    dataX = dataX(:);
    dataY = dataY(:);

    dataX2 = corrCenterXSpontbottom(id2,:);
    dataY2 = corrCenterYSpontbottom(id2,:);
    dataX2 = dataX2(:);
    dataY2 = dataY2(:);

    dataX = dataX2;
    dataY = dataY2;
    % 
    % dataX = [dataX;dataX2];
    % dataY = [dataY;dataY2];

    W = 10;
    yl = [35,520];
    XA = 0:W:1276;
    YA = 0:W:576;
    MATR = zeros(length(XA)-1,length(YA)-1);
    xcnt = 0; 
    for x = 0:W:1276-W
        xcnt = xcnt+1;
        tmp1 = find(dataX>x);
        tmp = find(dataX(tmp1)<=x+W);
        tmp1 = tmp1(tmp);
        ycnt = 0;
        for y =0:W:576-W
            ycnt = ycnt+1;
            tmp2 = find(dataY(tmp1)>y);
            tmp3 = tmp1(tmp2);
            tmp = find(dataY(tmp3)<=y+W);
            tmp3 = tmp3(tmp);
            MATR(xcnt,ycnt) = 100/length(dataX)*length(tmp3);
        end
    end
    figure
    imagesc(MATR',[0,1])
    colormap(flipud(gray))
    hold on
    tmp = find(YA<yl(1));y1 = tmp(end);
    tmp = find(YA<yl(end));y2 = tmp(end);
    rectangle('position',[0.5 y1+0.5 size(MATR,1) y2-y1],'edgecolor','k')
    box off
    axis off
    set(gca,'plotboxaspectratio',[size(MATR,1) (y2-y1)  1])
    % set(gca,'xtick',0.5:5:size(MATR,1)+0.5,'xticklabel',XA(1:5:end))

end
%%
animalID = table2array(table_corrCenterallStimulibottom(:,1));
species = table2array(table_corrCenterallStimulibottom(:,12));
stim = table2array(table_corrCenterallStimulibottom(:,4));
speciesID = zeros(length(species),1);
tmp = ismember(species,'BW');
speciesID(tmp) = 1;
tmp = ismember(species,'PO');
speciesID(tmp) = 2;
uA = unique(animalID);
stypes = {'looming','loom5','loomslow2','loomslow5','tone2'};
specnames = {'BW','PO'};
col2 = othercolor('Greens8',901);
figure

for l = 1:length(stypes)
    alldataB = [];
    alldataP =[];
    for a = 1:length(uA)
        currid = find(animalID == uA(a));
        tmp = find(ismember(stim(currid),stypes{l}));
        tmp = tmp(1);

        if speciesID(currid(tmp))==1
            subplot(5,2,l*2-1)
        else
            subplot(5,2,l*2)
        end
        data = corrCenterallStimulibottom(currid(tmp),1500:2400);
        X = corrCenterXallStimulibottom(currid(tmp),1500:2400);
        Y = corrCenterYallStimulibottom(currid(tmp),1500:2400);
        tst = find(data>200);
        % if ~isempty(tst)
        %     return
        % end
        % for d = 1:length(tst)
        %     data(tst(d)) = data(tst(d)-1);
        % end
        if speciesID(currid(tmp))==1
            alldataB = [alldataB;data];
        else
            alldataP = [alldataP;data];
        end
        plot(data)
        % scatter(X,Y,5,col2)
        hold on

    end
    subplot(5,2,l*2-1)
    title([stypes{l},' - BW'])
    % plot(mean(alldataB),'-k','linewidth',2)
    plot([300 300],[ 0 180],'-k')
    if l ==1
        D = 60;
        N = 2;
    elseif l == 2
        D = 60;
        N = 5;
    elseif l == 3
        D = 120;
        N = 2;
    elseif l == 4
        D = 120;
        N = 5;
    end
    if l<5
        for n = 1:N-1
            plot([300+n*D 300+n*D],[0 160],'--k')
        end
    end

    subplot(5,2,l*2)
    title([stypes{l},' - PO'])
    % plot(mean(alldataP),'-k','linewidth',2)
    plot([300 300],[ 0 180],'-k')
    if l<5
        for n = 1:N-1
            plot([300+n*D 300+n*D],[0 160],'--k')
        end
    end
end

%%
figure
for s = 1:2
    tmp = find(speciesID==s);
    data = corrCenterallStimulibottom(tmp,1:1800);
    tmp2 = find(data>180);
    data(tmp) = NaN;
    all2 = data(:);
    s1 = sort(all2);
    thr = length(s1)*0.95;
    thr2 = length(s1)*0.05;
    s1(round(thr))
    s1(round(thr2))
    cdfplot(data(:))
    hold on
end
%%
animalID = table2array(table_corrCenterallStimulibottom(:,1));
species = table2array(table_corrCenterallStimulibottom(:,12));
stim = table2array(table_corrCenterallStimulibottom(:,4));
speciesID = zeros(length(species),1);
tmp = ismember(species,'BW');
speciesID(tmp) = 1;
tmp = ismember(species,'PO');
speciesID(tmp) = 2;
uA = unique(animalID);
stypes = {'looming','loom5','loomslow2','loomslow5','tone2'};
specnames = {'BW','PO'};
col2 = othercolor('Greens8',901);
spcol ='br';

MARB = [3 4, 9, 7, 12 3 4 6 17 3 9];

f1 = figure; f2 = figure;

for l = 1:length(stypes)
    alldataB = [];
    alldataP =[];
    for a = 1:length(uA)
        figure(f1)
        currid = find(animalID == uA(a));
        tmp = find(ismember(stim(currid),stypes{l}));
        tmp = tmp(1);

        data = corrCenterallStimulibottom(currid(tmp),1801:2400);
        escp = find(data>35); 
        DE = diff(escp);
        found = 0; cnt = 0;
        while found ==0 && cnt<length(DE)-4
            cnt = cnt+1;
            if sum(DE(cnt:cnt+3))==4
                found = 1;
            end
            
        end
        if found == 1
            escp = escp(cnt);
        else
            escp = 0;
        end
        
        % escp = escp(1);
        jit = randi(10)/50;
        jit2 = randi(2);
        if jit2 == 1
            jit = -jit;
        end
        plot(l+jit,(escp+9)*1000/60/1000,'o','markeredgecolor',spcol(speciesID(currid(tmp))))
        hold on
        if speciesID(currid(tmp)) == 1
            alldataB = [alldataB;(escp+9)*1000/60/1000];
            
                figure(f2)
                subplot(1,5,l)
                plot(MARB(a),(escp+9)*1000/60/1000,'ob')
                hold on
           
        else
            alldataP = [alldataP;(escp+9)*1000/60/1000];
            
                figure(f2)
                    subplot(1,5,l)
                plot(MARB(a),(escp+9)*1000/60/1000,'or')
                hold on
           
        end


    end
    figure(f1)
    plot([l-0.4 l+0.4],[median(alldataB) median(alldataB)],'-b','linewidth',2)
    plot([l-0.4 l+0.4],[median(alldataP) median(alldataP)],'-r','linewidth',2)
end
figure(f1)
axis([0 6 0 7])
set(gca,'xtick',1:5,'xticklabel',stypes)
