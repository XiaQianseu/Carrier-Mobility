set style data dots
set nokey
set xrange [0: 3.11515]
set yrange [ -8.35273 :  4.57851]
set arrow from  1.14022,  -8.35273 to  1.14022,   4.57851 nohead
set arrow from  1.79853,  -8.35273 to  1.79853,   4.57851 nohead
set xtics ("G"  0.00000,"M"  1.14022,"K"  1.79853,"G"  3.11515)
 plot "mos_band.dat"
