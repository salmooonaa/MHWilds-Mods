local ui, reset, tick, saves = {}, {}, {}, {}
local function sub(list) return function(fn) list[#list+1]=fn end end
re={on_draw_ui=sub(ui), on_script_reset=sub(reset), on_config_save=sub(saves), on_frame=sub(tick)}
local starts,checks=0,0
local function report(line)
    print(line)
    if line:find("BOOT ",1,true) and line:find("state=queued",1,true) then starts=starts+1 end
    if line:find("CHECK ",1,true) then checks=checks+1 end
end
log={info=report, warn=report, error=report}
json={dump_file=function(_,cfg)assert(type(cfg.enabled)=="boolean")return true end}
local function no()end
local function edit(_,val)return false,val end
local capture=false
imgui={load_font=function()return 0 end,push_font=no,pop_font=no,push_id=no,pop_id=no,
 button=function(k)return k:find("写入诊断日志",1,true)~=nil end, combo=edit, input_text=edit,slider_int=edit,
 same_line=no, text=no, separator=no, set_next_item_width=no,
 collapsing_header=function(s) print("UI",s) return true end,
 checkbox=function(k,v)
 if not capture and k:find("训练场实时抓包",1,true) then capture=true return true,true end
 return false,v end}
function show()
 for _,f in ipairs(tick) do f() end
 for _,f in ipairs(ui) do f() end
 assert(starts==4 and checks==4)
 assert(#ui==4 and #reset==4 and #tick==4 and #saves==4)
end
function done()
 for _,f in ipairs(ui) do f() end
 assert(checks==8)
 for _,f in ipairs(saves) do f() end
 for _,f in ipairs(reset) do f() end
end
