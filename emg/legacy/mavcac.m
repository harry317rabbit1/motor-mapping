function [emg_mav] = mavcac(stimulate, emg_data, emg_threshold, time_frag, sti_fs,emg_fs)

[m,n]= size(stimulate);
[h,k]=size(emg_data);
emg_data=abs(emg_data);
sti_time=find(stimulate>1000);
sti_space=sti_fs*2;

pnum=1;
sti_point(1,1)=sti_time(1);
for i=1:length(sti_time)
    if(sti_time(i)-sti_point(1,pnum)<sti_space/8)
        continue;
    else
        pnum=pnum+1;
        sti_point(1,pnum)=sti_time(i);
    end
end

emg_mav=zeros(h,length(sti_point));
time_end=fix(time_frag*emg_fs);
emg_spark_space=fix(emg_fs*0.1);
for i=1:length(sti_point)
    sti_real_time=sti_point(i)*1e6/sti_fs+0.02*1e6;%in s
    emg_begin_p=fix(sti_real_time*emg_fs/1e6);
    for j=1:h
        try

            emg_mav(j,i)=sum(emg_data(j,emg_begin_p:time_end+emg_begin_p))/emg_fs;

        catch
          emg_mav(j,i)=0;
        end
    end
end

end
