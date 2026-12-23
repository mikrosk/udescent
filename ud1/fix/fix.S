| Fixed-point routines
| Translated from fix/fix.asm.

#include "fix_m68k.inc"

	.globl	fix_trunc,sin_table,cos_table
	.globl	fix_fastsincos,fix_sincos,fix_acos,fix_asin,fix_atan2,long_sqrt,quad_sqrt,fix_sqrt

	.section .rodata

|added to a quotient before it is rounded to the nearest integer: together this rounds
|towards zero. index 0 for positive quotients, -1 for negative ones. 2^-33 less than 0.5,
|so that no quotient of 32-bit numbers is rounded away from zero, and integers stay.
	.balign	8
	.long	0x3fdfffff,0xffe00000
fix_trunc:
	.long	0xbfdfffff,0xffe00000

sin_table:
	.word	0,402,804,1205,1606,2006,2404,2801
	.word	3196,3590,3981,4370,4756,5139,5520,5897
	.word	6270,6639,7005,7366,7723,8076,8423,8765
	.word	9102,9434,9760,10080,10394,10702,11003,11297
	.word	11585,11866,12140,12406,12665,12916,13160,13395
	.word	13623,13842,14053,14256,14449,14635,14811,14978
	.word	15137,15286,15426,15557,15679,15791,15893,15986
	.word	16069,16143,16207,16261,16305,16340,16364,16379
cos_table:
	.word	16384,16379,16364,16340,16305,16261,16207,16143
	.word	16069,15986,15893,15791,15679,15557,15426,15286
	.word	15137,14978,14811,14635,14449,14256,14053,13842
	.word	13623,13395,13160,12916,12665,12406,12140,11866
	.word	11585,11297,11003,10702,10394,10080,9760,9434
	.word	9102,8765,8423,8076,7723,7366,7005,6639
	.word	6270,5897,5520,5139,4756,4370,3981,3590
	.word	3196,2801,2404,2006,1606,1205,804,402
	.word	0,-402,-804,-1205,-1606,-2006,-2404,-2801
	.word	-3196,-3590,-3981,-4370,-4756,-5139,-5520,-5897
	.word	-6270,-6639,-7005,-7366,-7723,-8076,-8423,-8765
	.word	-9102,-9434,-9760,-10080,-10394,-10702,-11003,-11297
	.word	-11585,-11866,-12140,-12406,-12665,-12916,-13160,-13395
	.word	-13623,-13842,-14053,-14256,-14449,-14635,-14811,-14978
	.word	-15137,-15286,-15426,-15557,-15679,-15791,-15893,-15986
	.word	-16069,-16143,-16207,-16261,-16305,-16340,-16364,-16379
	.word	-16384,-16379,-16364,-16340,-16305,-16261,-16207,-16143
	.word	-16069,-15986,-15893,-15791,-15679,-15557,-15426,-15286
	.word	-15137,-14978,-14811,-14635,-14449,-14256,-14053,-13842
	.word	-13623,-13395,-13160,-12916,-12665,-12406,-12140,-11866
	.word	-11585,-11297,-11003,-10702,-10394,-10080,-9760,-9434
	.word	-9102,-8765,-8423,-8076,-7723,-7366,-7005,-6639
	.word	-6270,-5897,-5520,-5139,-4756,-4370,-3981,-3590
	.word	-3196,-2801,-2404,-2006,-1606,-1205,-804,-402
	.word	0,402,804,1205,1606,2006,2404,2801
	.word	3196,3590,3981,4370,4756,5139,5520,5897
	.word	6270,6639,7005,7366,7723,8076,8423,8765
	.word	9102,9434,9760,10080,10394,10702,11003,11297
	.word	11585,11866,12140,12406,12665,12916,13160,13395
	.word	13623,13842,14053,14256,14449,14635,14811,14978
	.word	15137,15286,15426,15557,15679,15791,15893,15986
	.word	16069,16143,16207,16261,16305,16340,16364,16379
	.word	16384

asin_table:
	.word	0,41,81,122,163,204,244,285
	.word	326,367,408,448,489,530,571,612
	.word	652,693,734,775,816,857,897,938
	.word	979,1020,1061,1102,1143,1184,1225,1266
	.word	1307,1348,1389,1431,1472,1513,1554,1595
	.word	1636,1678,1719,1760,1802,1843,1884,1926
	.word	1967,2009,2050,2092,2134,2175,2217,2259
	.word	2300,2342,2384,2426,2468,2510,2551,2593
	.word	2636,2678,2720,2762,2804,2847,2889,2931
	.word	2974,3016,3059,3101,3144,3187,3229,3272
	.word	3315,3358,3401,3444,3487,3530,3573,3617
	.word	3660,3704,3747,3791,3834,3878,3922,3965
	.word	4009,4053,4097,4142,4186,4230,4275,4319
	.word	4364,4408,4453,4498,4543,4588,4633,4678
	.word	4723,4768,4814,4859,4905,4951,4997,5043
	.word	5089,5135,5181,5228,5274,5321,5367,5414
	.word	5461,5508,5556,5603,5651,5698,5746,5794
	.word	5842,5890,5938,5987,6035,6084,6133,6182
	.word	6231,6281,6330,6380,6430,6480,6530,6580
	.word	6631,6681,6732,6783,6835,6886,6938,6990
	.word	7042,7094,7147,7199,7252,7306,7359,7413
	.word	7466,7521,7575,7630,7684,7740,7795,7851
	.word	7907,7963,8019,8076,8133,8191,8249,8307
	.word	8365,8424,8483,8543,8602,8663,8723,8784
	.word	8846,8907,8970,9032,9095,9159,9223,9288
	.word	9353,9418,9484,9551,9618,9686,9754,9823
	.word	9892,9963,10034,10105,10177,10251,10324,10399
	.word	10475,10551,10628,10706,10785,10866,10947,11029
	.word	11113,11198,11284,11371,11460,11550,11642,11736
	.word	11831,11929,12028,12130,12234,12340,12449,12561
	.word	12677,12796,12919,13046,13178,13315,13459,13610
	.word	13770,13939,14121,14319,14538,14786,15079,15462
	.word	16384
	.word	16384	|extra for when exacty 1

acos_table:
	.word	16384,16343,16303,16262,16221,16180,16140,16099
	.word	16058,16017,15976,15936,15895,15854,15813,15772
	.word	15732,15691,15650,15609,15568,15527,15487,15446
	.word	15405,15364,15323,15282,15241,15200,15159,15118
	.word	15077,15036,14995,14953,14912,14871,14830,14789
	.word	14748,14706,14665,14624,14582,14541,14500,14458
	.word	14417,14375,14334,14292,14250,14209,14167,14125
	.word	14084,14042,14000,13958,13916,13874,13833,13791
	.word	13748,13706,13664,13622,13580,13537,13495,13453
	.word	13410,13368,13325,13283,13240,13197,13155,13112
	.word	13069,13026,12983,12940,12897,12854,12811,12767
	.word	12724,12680,12637,12593,12550,12506,12462,12419
	.word	12375,12331,12287,12242,12198,12154,12109,12065
	.word	12020,11976,11931,11886,11841,11796,11751,11706
	.word	11661,11616,11570,11525,11479,11433,11387,11341
	.word	11295,11249,11203,11156,11110,11063,11017,10970
	.word	10923,10876,10828,10781,10733,10686,10638,10590
	.word	10542,10494,10446,10397,10349,10300,10251,10202
	.word	10153,10103,10054,10004,9954,9904,9854,9804
	.word	9753,9703,9652,9601,9549,9498,9446,9394
	.word	9342,9290,9237,9185,9132,9078,9025,8971
	.word	8918,8863,8809,8754,8700,8644,8589,8533
	.word	8477,8421,8365,8308,8251,8193,8135,8077
	.word	8019,7960,7901,7841,7782,7721,7661,7600
	.word	7538,7477,7414,7352,7289,7225,7161,7096
	.word	7031,6966,6900,6833,6766,6698,6630,6561
	.word	6492,6421,6350,6279,6207,6133,6060,5985
	.word	5909,5833,5756,5678,5599,5518,5437,5355
	.word	5271,5186,5100,5013,4924,4834,4742,4648
	.word	4553,4455,4356,4254,4150,4044,3935,3823
	.word	3707,3588,3465,3338,3206,3069,2925,2774
	.word	2614,2445,2263,2065,1846,1598,1305,922
	.word	0
	.word	0	|extra for when exacty 1

	.text

	.balign	4
|takes angle, *sin, *cos. fills in sin&cos.
|either (or both) pointers can be null
fix_fastsincos:
	moveq	#0,%d1
	move.w	%d0,%d1
	lsr.l	#8,%d1	|get high byte
	move.l	%a0,%d2
	jeq	1f
	move.w	sin_table(%d1.l*2),%d0
	ext.l	%d0
	lsl.l	#2,%d0	|make a fix
	move.l	%d0,(%a0)
1:	move.l	%a1,%d2
	jeq	2f
	move.w	cos_table(%d1.l*2),%d0
	ext.l	%d0
	lsl.l	#2,%d0	|make a fix
	move.l	%d0,(%a1)
2:	rts

	.balign	4
|takes angle, *sin, *cos. fills in sin&cos.
|either (or both) pointers can be null
fix_sincos:
	move.l	%d3,-(%sp)
	moveq	#0,%d1
	move.w	%d0,%d1
	and.w	#0xff,%d0	|save low byte
	lsr.l	#8,%d1	|get high byte
	move.l	%a0,%d2
	jeq	1f
	move.w	sin_table(%d1.l*2),%d2
	move.w	sin_table+2(%d1.l*2),%d3
	sub.w	%d2,%d3
	muls.w	%d0,%d3	|mul by fraction
	ext.l	%d2
	asr.l	#8,%d3
	add.l	%d3,%d2	|add in frac part
	lsl.l	#2,%d2	|make a fix
	move.l	%d2,(%a0)
1:	move.l	%a1,%d2
	jeq	2f
	move.w	cos_table(%d1.l*2),%d2
	move.w	cos_table+2(%d1.l*2),%d3
	sub.w	%d2,%d3
	muls.w	%d0,%d3	|mul by fraction
	ext.l	%d2
	asr.l	#8,%d3
	add.l	%d3,%d2	|add in frac part
	lsl.l	#2,%d2	|make a fix
	move.l	%d2,(%a1)
2:	move.l	(%sp)+,%d3
	rts

	.balign	4
|takes cos angle, returns angle
fix_acos:
	move.l	%d0,%d2
	add.l	%d2,%d2
	subx.l	%d2,%d2	|save sign
	eor.l	%d2,%d0
	sub.l	%d2,%d0	|get abs value
	cmp.l	#0x10000,%d0
	jls	1f
	move.l	#0x10000,%d0
1:	moveq	#0,%d1
	move.l	%d2,%a1
	move.b	%d0,%d1	|save low byte (fraction)
	lsr.l	#8,%d0	|get high byte (+1 bit)
	lea	acos_table,%a0
	lea	(%a0,%d0.l*2),%a0
	move.w	(%a0)+,%d0
	move.w	(%a0),%d2
	sub.w	%d0,%d2
	muls.w	%d2,%d1	|mul by fraction
	move.l	%a1,%d2	|get sign back
	asr.l	#8,%d1
	add.w	%d1,%d0	|add in frac part
	eor.w	%d2,%d0
	sub.w	%d2,%d0	|make correct sign
	and.w	#0x8000,%d2	|zero or 1/2
	add.w	%d2,%d0
	rts

	.balign	4
|takes sin angle, returns angle
fix_asin:
	move.l	%d0,%d2
	add.l	%d2,%d2
	subx.l	%d2,%d2	|save sign
	eor.l	%d2,%d0
	sub.l	%d2,%d0	|get abs value
	cmp.l	#0x10000,%d0
	jls	1f
	move.l	#0x10000,%d0
1:	moveq	#0,%d1
	move.l	%d2,%a1
	move.b	%d0,%d1	|save low byte (fraction)
	lsr.l	#8,%d0	|get high byte (+1 bit)
	lea	asin_table,%a0
	lea	(%a0,%d0.l*2),%a0
	move.w	(%a0)+,%d0
	move.w	(%a0),%d2
	sub.w	%d0,%d2
	muls.w	%d2,%d1	|mul by fraction
	move.l	%a1,%d2	|get sign back
	asr.l	#8,%d1
	add.w	%d1,%d0	|add in frac part
	eor.w	%d2,%d0	|make sign correct
	sub.w	%d2,%d0
	rts

	.balign	4
|given cos & sin of an angle, return that angle. takes cos, sin.
|parms need not be normalized, that is, the ratio cos/sin must
|equal the ratio cos/sin of the angle, but the parms need not be the actual cos & sin.
|NOTE: this is different from the standard C atan2, since it is left-handed.
|uses either asin or acos, to get better precision
fix_atan2:
	movem.l	%d3-%d4,-(%sp)
	move.l	%d0,%d3	|cos
	move.l	%d1,%d4	|sin

	fmove.l	%d0,%fp0
	fmul.x	%fp0,%fp0
	fmove.l	%d1,%fp1
	fmul.x	%fp1,%fp1
	fadd.x	%fp1,%fp0
	sqrt_fp0	|fp1 = mag
	tst.l	%d0
	jeq	sign_ok	|abort!

|find smaller of two
	move.l	%d3,%d0
	jpl	1f
	neg.l	%d0
1:	move.l	%d4,%d1
	jpl	2f
	neg.l	%d1
2:	cmp.l	%d1,%d0	|compare x to y
	jlt	use_cos

|sin is smaller, use arcsin

	move.l	%d4,%d0
	jbsr	div_fp1	|normalize it
	jbsr	fix_asin	|get angle
	tst.l	%d3	|check sign of cos
	jpl	sign_ok
	sub.w	#0x8000,%d0	|adjust
	neg.w	%d0
sign_ok:
	movem.l	(%sp)+,%d3-%d4
	rts

|cos is smaller, use arccos

use_cos:
	move.l	%d3,%d0
	jbsr	div_fp1	|normalize it
	jbsr	fix_acos	|get angle
	tst.l	%d4	|get sign of sin
	jpl	1f
	neg.w	%d0	|make sign correct
1:	movem.l	(%sp)+,%d3-%d4
	rts

|fixdiv of d0 by fp1. returns d0. trashes d1, fp0
div_fp1:
	fmove.l	%d0,%fp0
	fdiv.x	%fp1,%fp0
	fmul.s	#0x47800000,%fp0	|65536.0
	fmove.s	%fp0,%d1
	add.l	%d1,%d1
	subx.l	%d1,%d1
	fadd.d	fix_trunc(%d1.l*8),%fp0
	fmove.l	%fp0,%d0
	rts

	.balign	4
|the root of a sum of squares has bit 31 set, or the sum is too big. same registers as sqrt_fp0
	.globl	fix_sqrt_big
fix_sqrt_big:
	fcmp.s	#0x5f000000,%fp0
	fjoge	1f	|can't do negative number!
	fmove.x	%fp1,%fp2
	fmul.x	%fp2,%fp2
	fsub.x	%fp0,%fp2
	fcmp.x	%fp1,%fp2	|64 bits are not enough to tell root-0.5 from the next smaller sum
	fjne	2f
	subq.l	#1,%d0
	fsub.s	#0x3f800000,%fp1
2:	fsub.s	#0x4f800000,%fp1	|2^32, bit 31 is the sign
	rts
1:	moveq	#0,%d0
	fmove.l	%d0,%fp1
	rts

	.balign	4
|takes a long, returns its square root in the low word
|the result is rounded to the nearest integer, like that of the
|Newtonian iteration in the PC version
long_sqrt:
	tst.l	%d0	|check sign
	jle	error	|zero or negative
	fsqrt.l	%d0,%fp0
	fmove.l	%fp0,%d0
	rts

|sqrt called with zero or negative input. return zero
error:	moveq	#0,%d0
	rts

	.balign	4
|takes low, high longword, returns the square root rounded to the nearest integer
quad_sqrt:
	tst.l	%d1	|check sign
	jmi	error	|can't do negative number!
	fmove.l	%d1,%fp0
	fmul.s	#0x4f800000,%fp0	|2^32
	fmove.l	%d0,%fp1
	tst.l	%d0
	jpl	1f
	fadd.s	#0x4f800000,%fp1	|the low longword is unsigned
1:	fadd.x	%fp1,%fp0
	sqrt_fp0
	rts

	.balign	4
|fixed-point square root
fix_sqrt:
	tst.l	%d0
	jle	error
	fsqrt.l	%d0,%fp0
	fmove.l	%fp0,%d0
	lsl.l	#8,%d0
	rts
