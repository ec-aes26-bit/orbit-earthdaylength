%% START
% A plotter to find the amount of time in a day a solar panel is exposed to
% sunlight as a function of latitude.
% Yes, the axial tilt will matter.

% 86400 seconds in a day
% 31536000 seconds in a year
%=========
% 1440 minutes in a day
% 525600 minutes in a year
%=========
clear;clc;

dt = 60;
t = 0:dt:31536000;

alpha = 23.4*(pi/180);   %Axial tilt angle
phi = 37.61*pi/180;        %Latitude of Solar array on Earth
lat = 38;
R = 149600000000;  %Radius of Earth orbit
r = 6371000;    %Radius of Earth
%=========
G = 6.67430E-11;%Gravitational constant
ms = 1.9891E+30;%Mass of sun (kg)
me = 5.9721E+24;%Mass of earth (kg)
%=========
theta = (1/240)*(pi/180)*t + 0;      %angle of Earth's rotation about polar axis
gamma = sqrt((G*ms)/(R^3))*t + 0;
%=========
day_length_grid = zeros(181, 365);
x = zeros(1,365*181);
y = zeros(1,365*181);

for i = -90:1:90

    phi = i*pi/180;        %Latitude of Solar array on Earth

    nx = R*cos(gamma) + r*cos(phi)*cos(theta)*cos(alpha) - r*sin(phi)*sin(alpha);
    ny = R*sin(gamma) + r*cos(phi)*sin(theta);
    nz = -r*cos(phi)*cos(theta)*sin(alpha) + r*sin(phi)*cos(alpha);

    nv = sqrt(nx.^2 + ny.^2 + nz.^2);

%plot(t, nv - R)
    hold on
    rv = ceil((nv - R)/R);
    set = diff(rv);
    sunsettime = find(set);
    tn = dt:dt:31536000;
    %plot(t, rv);
    %plot(tn, set);

%M=repmat(sunsettime(1:728)', 1,5)
%day = (1:2:sunsettime(end));
    dawn = sunsettime(1:2:end);
    dusk = sunsettime(2:2:end);
    day_length_1 = (1:365);
    for j = 1:365
        time_day_end = j*86400/dt;
        time_day_start = (j-1)*86400/dt;
        time_day_length = time_day_end - time_day_start;
        lit_at_start = rv(time_day_start + 1);
        sample = find((sunsettime<time_day_end) & (sunsettime>time_day_start));
        %rv(time_day_start + 1)
        if size(sample) == [1, 0]
            %disp(false)
            day_length_1(j) = time_day_length*not(lit_at_start);
        elseif size(sample) == [1, 1]
            if (lit_at_start)
                day_length_1(j) = time_day_end - sunsettime(sample(1));
            else
                day_length_1(j) = sunsettime(sample(1)) - time_day_start;
            end
        else
            if not(lit_at_start)
                day_length_1(j) = (time_day_length - (sunsettime(sample(2))-sunsettime(sample(1))));
            else
                day_length_1(j) = sunsettime(sample(2))-sunsettime(sample(1));
            end
        end
        day_length_1;
        
    end
    day_length(172:365) = day_length_1(1:194);
    day_length(1:170) = day_length_1(195:364);
    day_length(171) = day_length_1(364);
    %plot(1:365, day_length);
    
    day_length_grid(i+91,:) = day_length;
    %((i+90)*365+1):(i+91)*365
    y(((i+90)*365+1):(i+91)*365) = i;
    x(((i+90)*365+1):(i+91)*365) = 1:365;
    z(((i+90)*365+1):(i+91)*365) = day_length;
    i
end
((i+90)*365+1):(i+91)*365
x(36000)
y(36000)
day_length_grid;

%int = fzero(nv(t) - R, 0)
% interpolates points
%xlin = linspace(-180, 180, 100);
%ylin = linspace(min(y), max(y), 100);


[X,Y] = meshgrid(1:365, -90:90);
Z = griddata(x,y,z,X,Y,"cubic");

% plots result
mesh(X,Y,Z)
axis tight; hold on
%plot3(x,y,z,'.','MarkerSize',1)
ylabel("Latitude");
xlabel("Days from January 1st");
zlabel("Time exposure per day, minutes");
hold off

plot(x(((lat+90)*365+1):(lat+91)*365), z(((lat+90)*365+1):(lat+91)*365))
ylabel("Day Length, minutes");
xlabel("Days from January 1st");
title("Time of Sunlight Exposure Every Day of a Year")
hold off