function micedataana(inputDir, outputDir)
% 旧版计数值分析。输出到不存在的新目录，不写入输入目录。
assert(isfolder(inputDir) && ~isfolder(outputDir), 'Check input and choose a new output folder.');
assert(exist('openNSx','file') == 2, 'Add NPMK to the MATLAB path first.');
filepath=string(inputDir);
CHUSED=[1,3,5,7,9,11,13,15];%Input channels from which data was collected
LATENCY_THRESHOLD=50;% threshold to caculate latency
INTEGRAL_THRESHOLD=50;% threshold to caculate integral
INTEGRAL_TIME=0.07;%time after begin wave point of emg, used to caculate integral value, unit in s
FINDEXTRE_TIME=0.05;%time after begin wave point to find max and min value, unit in s
emg_fs=1000;%sample frequence of emg sampling
sti_fs=10000;%sample frequence of stimulation signal sampling

%%data describtion
yspace=400;%interval in y direction
ystart=-2000;%begin point in y direction
yend=2400;%end point in y direction
xspace=40;%interval in x direction
xstart=0;%begin point in x direction
xend=400;%end point in x direction

latr=0;
latc=0;

for yident=ystart:yspace:yend
    if yident==0
        ypath='000';
    else
        ypath=num2str(yident);
    end
    latr=latr+1;
    latc=0;
    for xident=xstart:xspace:xend
        latc=latc+1;
        if xident<100
            if xident<10
                stimulatefilepath=filepath+'\'+ypath+'\datafile00'+num2str(xident)+'.ns4';
                emgfilepath=filepath+'\'+ypath+'\datafile00'+num2str(xident)+'.ns2';
            else
                stimulatefilepath=filepath+'\'+ypath+'\datafile0'+num2str(xident)+'.ns4';
                emgfilepath=filepath+'\'+ypath+'\datafile0'+num2str(xident)+'.ns2';
            end
        else
            stimulatefilepath=filepath+'\'+ypath+'\datafile'+num2str(xident)+'.ns4';
            emgfilepath=filepath+'\'+ypath+'\datafile'+num2str(xident)+'.ns2';
        end
        try
            stimulate_raw=openNSx('read',char(stimulatefilepath));
            emg_raw=openNSx('read',char(emgfilepath));
            stimulate_data_raw=stimulate_raw.Data;
            [m,n]=size(stimulate_data_raw);
            emg_data_raw=emg_raw.Data;
            [k,h]= size(emg_data_raw);
            if(m<=0||n<=0||k<=0||h<=0)
                y=yident %data got error
                x=xident %data got error
                latency_database{latr,latc}=[0];
                mav_database{latr,latc}=[0];
                max_database{latr,latc}=[0];
                min_database{latr,latc}=[0];
                continue;
            else
            end
            stimulate_data=stimulate_data_raw(1,:);
            emg_data=emg_data_raw(CHUSED,:);
            latency_database{latr,latc}=latency(stimulate_data,emg_data,LATENCY_THRESHOLD,sti_fs,emg_fs);
            mav_database{latr,latc}=mavcac(stimulate_data, emg_data, LATENCY_THRESHOLD,INTEGRAL_TIME,sti_fs,emg_fs);
            [max_database{latr,latc},min_database{latr,latc}]=maxmin(stimulate_data, emg_data, LATENCY_THRESHOLD,FINDEXTRE_TIME,sti_fs,emg_fs);
        catch err
            warning('EMG:Read','X=%d, Y=%d: %s', xident, yident, err.message);
            latency_database{latr,latc}=[0];
            mav_database{latr,latc}=[0];
            max_database{latr,latc}=[0];
            min_database{latr,latc}=[0];
        end
    end
end

%% data display
mkdir(outputDir);
latency_filename=fullfile(outputDir,'latencyresult.xlsx');
mav_filename=fullfile(outputDir,'mavresult.xlsx');
max_filename=fullfile(outputDir,'maxresult.xlsx');
min_filename=fullfile(outputDir,'minresult.xlsx');
latr=0;
tableinter=2;
stitimes=5;
for channel_iter=1:length(CHUSED)
    channelname="CH"+num2str(CHUSED(channel_iter));
    tableinter=2;
    latency_data=zeros(1+numel(ystart:yspace:yend)*(stitimes+1),numel(xstart:xspace:xend));
    mav_data=latency_data;
    max_data=latency_data;
    min_data=latency_data;
    latr=0;
    for yident=ystart:yspace:yend
        latr=latr+1;
        latc=0;
        for xident=xstart:xspace:xend
            latc=latc+1;
            try
                latency_data(1,latc)=xident;
                latency_data(tableinter,latc)=mean(latency_database{latr,latc}(channel_iter,1:stitimes));
                latency_data(tableinter+1:tableinter+stitimes,latc) = latency_database{latr,latc}(channel_iter,1:stitimes)';

                mav_data(1,latc)=xident;
                mav_data(tableinter,latc)=mean(mav_database{latr,latc}(channel_iter,1:stitimes));
                mav_data(tableinter+1:tableinter+stitimes,latc) = mav_database{latr,latc}(channel_iter,1:stitimes)';

                max_data(1,latc)=xident;
                max_data(tableinter,latc)=mean(max_database{latr,latc}(channel_iter,1:stitimes));
                max_data(tableinter+1:tableinter+stitimes,latc) = max_database{latr,latc}(channel_iter,1:stitimes)';

                min_data(1,latc)=xident;
                min_data(tableinter,latc)=mean(min_database{latr,latc}(channel_iter,1:stitimes));
                min_data(tableinter+1:tableinter+stitimes,latc) = min_database{latr,latc}(channel_iter,1:stitimes)';
            catch
                warning('EMG:Incomplete','X=%d, Y=%d: incomplete repeats',xident,yident);
            end
        end
        ylabel(tableinter,1)=555;
        for i=tableinter+1:tableinter+stitimes
            ylabel(i,1)=yident;
        end
       tableinter=tableinter+stitimes+1;
    end

    writetable(table(ylabel,latency_data),latency_filename,'Sheet',channelname,'WriteVariableNames',false);
    writetable(table(ylabel,mav_data),mav_filename,'Sheet',channelname,'WriteVariableNames',false);
    writetable(table(ylabel,max_data),max_filename,'Sheet',channelname,'WriteVariableNames',false);
    writetable(table(ylabel,min_data),min_filename,'Sheet',channelname,'WriteVariableNames',false);
    %save table
end

end
