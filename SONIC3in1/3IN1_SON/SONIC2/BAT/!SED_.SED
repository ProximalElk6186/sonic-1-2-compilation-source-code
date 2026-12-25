# ラベルの変更

s/\.0/?0/g
s/\.1/?1/g
s/\.2/?2/g
s/\.3/?3/g
s/\.4/?4/g
s/\.5/?5/g
s/\.6/?6/g
s/\.7/?7/g
s/\.8/?8/g
s/\.9/?9/g
s/\.a/?a/g
s/\.b/?b/g
s/\.c/?c/g
s/\.d/?d/g
s/\.e/?e/g
s/\.f/?f/g
s/\.g/?g/g
s/\.h/?h/g
s/\.i/?i/g
s/\.j/?j/g
s/\.k/?k/g
s/\.l/?l/g
s/\.m/?m/g
s/\.n/?n/g
s/\.o/?o/g
s/\.p/?p/g
s/\.q/?q/g
s/\.r/?r/g
s/\.s/?s/g
s/\.t/?t/g
s/\.u/?u/g
s/\.v/?v/g
s/\.w/?w/g
s/\.x/?x/g
s/\.y/?y/g
s/\.z/?z/g

#

s/?and/.and/g

# 各ニーモニック対応

s/?s\t/.s\t/g
s/?b\t/.b\t/g
s/?w\t/.w\t/g
s/?l\t/.l\t/g

s/?s)/.s)/g
s/?b)/.b)/g
s/?w)/.w)/g
s/?l)/.l)/g

s/?s,/.s,/g
s/?b,/.b,/g
s/?w,/.w,/g
s/?l,/.l,/g


# 擬似命令変更
s/\tADDSYM/;;;\tADDSYM/g
s/\taddsym/;;;\taddsym/g
s/\talign/;;;\talign/g
s/\teven/;;;\teven/g
s/\tnolist/;;;\tnolist/
s/\tlist/;;;\tlist/

s/>>/.shr./g


# ｉｆ分の変更

s/\tifne\t/\tifnz\t/g
s/\tendc/\tendif/g
s/\tIFNE\t/\tIFNZ\t/g
s/\tENDC/\tENDIF/g

# ファイル名対応

s/?lib"/.lib"/g
s/?lib"/.lib"/g
s/?asm"/.asm"/g
s/?mc2"/.mc2"/g
s/?prg"/.prg"/g
s/?tbl"/.tbl"/g
s/?dat"/.dat"/g
s/?equ"/.equ"/g
s/?lis"/.lis"/g
s/?exe"/.exe"/g

s/"//g
