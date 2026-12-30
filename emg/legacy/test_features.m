function test_features()
% 合成脉冲，核验 1 起算的潜伏期、含端点的窗口及计数值积分。
stimulus = zeros(1,10000);
stimulus(1000:1020) = 1100;
stimulus(5000:5020) = 1100;
wave = zeros(1,1000);
wave([125 525]) = -60;
wave([130 530]) = 80;
offset = latency(stimulus,wave,50,10000,1000);
integral = mavcac(stimulus,wave,50,0.07,10000,1000);
[hi,lo] = maxmin(stimulus,wave,50,0.05,10000,1000);
assert(isequal(offset,[0.026 0.026]));
assert(isequal(integral,[0.14 0.14]));
assert(isequal(hi,[80 80]) && isequal(lo,[-60 -60]));
end
