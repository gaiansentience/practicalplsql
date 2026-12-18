

with base as (
    select 
to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"1 of 99","chunkSize":34,"offset":1}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"2 of 99","chunkSize":34,"offset":35}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"3 of 99","chunkSize":34,"offset":69}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"4 of 99","chunkSize":34,"offset":103}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"5 of 99","chunkSize":34,"offset":137}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"6 of 99","chunkSize":34,"offset":171}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"7 of 99","chunkSize":34,"offset":205}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"8 of 99","chunkSize":34,"offset":239}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"9 of 99","chunkSize":34,"offset":273}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"10 of 99","chunkSize":34,"offset":307}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"11 of 99","chunkSize":34,"offset":341}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"12 of 99","chunkSize":34,"offset":375}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"13 of 99","chunkSize":34,"offset":409}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"14 of 99","chunkSize":34,"offset":443}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"15 of 99","chunkSize":34,"offset":477}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"16 of 99","chunkSize":34,"offset":511}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"17 of 99","chunkSize":34,"offset":545}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"18 of 99","chunkSize":34,"offset":579}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"19 of 99","chunkSize":34,"offset":613}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"20 of 99","chunkSize":34,"offset":647}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"21 of 99","chunkSize":34,"offset":681}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"22 of 99","chunkSize":34,"offset":715}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"23 of 99","chunkSize":34,"offset":749}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"24 of 99","chunkSize":34,"offset":783}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"25 of 99","chunkSize":34,"offset":817}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"26 of 99","chunkSize":34,"offset":851}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"27 of 99","chunkSize":34,"offset":885}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"28 of 99","chunkSize":34,"offset":919}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"29 of 99","chunkSize":34,"offset":953}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"30 of 99","chunkSize":34,"offset":987}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"31 of 99","chunkSize":34,"offset":1021}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"32 of 99","chunkSize":34,"offset":1055}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"33 of 99","chunkSize":34,"offset":1089}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"34 of 99","chunkSize":34,"offset":1123}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"35 of 99","chunkSize":34,"offset":1157}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"36 of 99","chunkSize":34,"offset":1191}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"37 of 99","chunkSize":34,"offset":1225}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"38 of 99","chunkSize":34,"offset":1259}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"39 of 99","chunkSize":34,"offset":1293}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"40 of 99","chunkSize":34,"offset":1327}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"41 of 99","chunkSize":34,"offset":1361}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"42 of 99","chunkSize":34,"offset":1395}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"43 of 99","chunkSize":34,"offset":1429}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"44 of 99","chunkSize":34,"offset":1463}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"45 of 99","chunkSize":34,"offset":1497}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"46 of 99","chunkSize":34,"offset":1531}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"47 of 99","chunkSize":34,"offset":1565}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"48 of 99","chunkSize":34,"offset":1599}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"49 of 99","chunkSize":34,"offset":1633}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"50 of 99","chunkSize":34,"offset":1667}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"51 of 99","chunkSize":34,"offset":1701}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"52 of 99","chunkSize":34,"offset":1735}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"53 of 99","chunkSize":34,"offset":1769}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"54 of 99","chunkSize":34,"offset":1803}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"55 of 99","chunkSize":34,"offset":1837}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"56 of 99","chunkSize":34,"offset":1871}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"57 of 99","chunkSize":34,"offset":1905}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"58 of 99","chunkSize":34,"offset":1939}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"59 of 99","chunkSize":34,"offset":1973}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"60 of 99","chunkSize":34,"offset":2007}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"61 of 99","chunkSize":34,"offset":2041}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"62 of 99","chunkSize":34,"offset":2075}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"63 of 99","chunkSize":34,"offset":2109}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"64 of 99","chunkSize":34,"offset":2143}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"65 of 99","chunkSize":34,"offset":2177}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"66 of 99","chunkSize":34,"offset":2211}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"67 of 99","chunkSize":34,"offset":2245}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"68 of 99","chunkSize":34,"offset":2279}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"69 of 99","chunkSize":34,"offset":2313}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"70 of 99","chunkSize":34,"offset":2347}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"71 of 99","chunkSize":34,"offset":2381}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"72 of 99","chunkSize":34,"offset":2415}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"73 of 99","chunkSize":34,"offset":2449}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"74 of 99","chunkSize":34,"offset":2483}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"75 of 99","chunkSize":34,"offset":2517}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"76 of 99","chunkSize":34,"offset":2551}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"77 of 99","chunkSize":34,"offset":2585}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"78 of 99","chunkSize":34,"offset":2619}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"79 of 99","chunkSize":34,"offset":2653}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"80 of 99","chunkSize":34,"offset":2687}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"81 of 99","chunkSize":34,"offset":2721}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"82 of 99","chunkSize":34,"offset":2755}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"83 of 99","chunkSize":34,"offset":2789}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"84 of 99","chunkSize":34,"offset":2823}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"85 of 99","chunkSize":34,"offset":2857}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"86 of 99","chunkSize":34,"offset":2891}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"87 of 99","chunkSize":34,"offset":2925}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"88 of 99","chunkSize":34,"offset":2959}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"89 of 99","chunkSize":34,"offset":2993}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"90 of 99","chunkSize":34,"offset":3027}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"91 of 99","chunkSize":34,"offset":3061}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"92 of 99","chunkSize":34,"offset":3095}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"93 of 99","chunkSize":34,"offset":3129}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"94 of 99","chunkSize":34,"offset":3163}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"95 of 99","chunkSize":34,"offset":3197}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"96 of 99","chunkSize":34,"offset":3231}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"97 of 99","chunkSize":34,"offset":3265}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"98 of 99","chunkSize":34,"offset":3299}
|| to_clob(q'[99 red balloons! 99 luftballons!  ]') --{"chunk":"99 of 99","chunkSize":34,"offset":3333}

as input 
--from dual
) 
select input 
from base
/
