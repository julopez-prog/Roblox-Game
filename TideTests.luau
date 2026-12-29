return function(R)
    local n = 0
    local function check(label, ok)
        assert(ok,label)
        n += 1
    end
    for i,row in ipairs({
        {10,10,2,1,5,5,5,5}, {10,10,2,1.5,4,5,5,6}, {10,10,2,4,2,7,3,8},
        {5,10,2,1,3,6,0,7}, {15,15,3,1.5,5,8,7,10}, {1,10,2,4,0,9,0,10}
    }) do
        local a = {hp=row[1],max=row[2],power=row[3],range=1}
        local d = {hp=row[2],max=row[2],guard=row[3],range=1}
        local v = R.exchange(a,d,row[4],1)
        check("6.2 row "..i,v.hit==row[5] and v.counter==row[6] and v.attacker==row[7] and v.defender==row[8])
        if i==6 then
            local again = R.exchange(a,d,4,1)
            check("QA-10",again.hit==0 and again.counter==9 and again.attacker==0 and a.hp==1)
        end
    end
    local a,d={hp=10,max=10,power=2,range=2},{hp=10,max=10,guard=2,range=1}
    check("range",R.exchange(a,d,1,2).counter==0)
    d.hp=1
    check("lethal",R.exchange(a,d,1,1).counter==0)
    local b={{x=1,y=1},{x=2,y=1,reef=true},{x=3,y=1,mud=true}}
    check("low tide",R.route(b,1,{2,3},3,1,1)==3)
    check("high tide",R.route(b,1,{2},3,2,1)==nil)
    b[2].buoy=1
    check("buoy",R.route(b,1,{2},1,2,1)==2)
    check("cost",R.route(b,1,{2,3},2,2,1)==nil)
    check("no jumps",R.route(b,1,{3},3,1,1)==nil)
    b[2].control=2
    local id,left=R.route(b,1,{2,3},3,1,1)
    check("QA-12 movement",id==2 and left==0)
    local u={hp=1,max=10,team=1,start=2,tile=2,poison=true}
    local site,spent=R.capture(u,{id=2})
    check("QA-01",site.owner==1 and spent.spent and spent.tile==2 and not u.spent)
    local healed=R.recover(u)
    check("QA-08",healed.hp==1 and not healed.poison and healed.spent)
    local port=R.grow(3,0,-6,1)
    check("QA-05",port.income==0 and port.capacity==4)
    port=R.grow(1,0,6)
    check("carry",port.level==3 and port.progress==1)
    check("QA-11",R.research(2,2,true)==6 and R.research(2,3,true)==7 and R.research(3,3,false)==13)
    local events={}
    for _,pair in ipairs({{55,20},{150,5},{4,100},{11,50},{70,5},{2,250},{2,400},{2,250},{5,100},{6,200},{4,300},{60,5}}) do
        table.insert(events,{count=pair[1],value=pair[2]})
    end
    local raw,final=R.score(events,206)
    check("D line items",raw==8150 and final==16789)
    local _,published=R.score({{count=1,value=8550}},206)
    check("D printed subtotal",published==17613)
    local s,won=R.signal(2,2,6)
    check("win",s==3 and won)
    check("reset",R.signal(2,1,4)==0 and R.signal(2,0,5)==2)
    return n
end
