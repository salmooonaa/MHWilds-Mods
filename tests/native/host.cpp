// Offline only. Feed the project's TSV catalog before loading the four Lua files.
// No game code, game memory, real function calls, mod loader or hook installation.
#include <sol/sol.hpp>
#include <cstdint>
#include <deque>
#include <iostream>
#include <map>
#include <sstream>
#include <string>
#include <vector>

struct Type;
struct Field {
    Type *owner, *kind;
    std::string name;
    bool stat, literal;
    std::string value;
};
struct Method {
    Type *owner, *result;
    std::string name, signature;
    bool stat;
    void *function;
    std::vector<Type*> params;
};
struct Type {
    std::string name;
    Type *parent=nullptr;
    std::map<std::string, Field> fields;
    std::map<std::string, Method> methods;
};
struct Object {};
struct Framework {};

// Reuse the ordinary project fixtures. Only synthetic integer tokens pass through
// void*. No pointer is dereferenced. REF passes two additional hidden arguments.
static int fixture(int argc, char** argv) {
    const int first = std::string(argv[1]) == "-E" ? 2 : 1;
    sol::state lua;
    lua.open_libraries();
    auto arg = lua.create_named_table("arg");
    for (int i = first; i < argc; ++i) arg[i - first] = std::string(argv[i]);
    auto wire = lua.create_named_table("wire");
    // The fixture owns the synthetic tables. Expose opaque Lua userdata to
    // the mod, with the fixture adapter supplying only the bound methods.
    lua_getglobal(lua.lua_state(), "wire");
    lua_pushcfunction(lua.lua_state(), [](lua_State* state) -> int {
        luaL_checktype(state, 1, LUA_TTABLE);
        lua_newuserdatauv(state, 1, 0);
        lua_pushvalue(state, 1);
        lua_setmetatable(state, -2);
        return 1;
    });
    lua_setfield(lua.lua_state(), -2, "box");
    lua_pop(lua.lua_state(), 1);
    wire["ptr"] = [](int64_t x) { return (void*)(intptr_t)x; };
    wire["integer"] = [](void* p) { return int64_t(intptr_t(p)); };
    wire["invoke"] = [](sol::protected_function fn, void* p) {
        auto result = fn(p);
        if (!result.valid()) throw sol::error(result);
        if (result.get_type() != sol::type::lightuserdata) throw sol::error("post must return void*");
        return result.get<void*>();
    };
    wire["pre"] = [&](sol::protected_function fn, sol::table args, int n) {
        auto slots = lua.create_table();
        for (int i = 1; i <= n; ++i) slots[i] = args[i].get<void*>();
        slots[n+1] = (void*)uintptr_t(11);
        slots[n+2] = (void*)uintptr_t(12);
        auto result = fn(slots);
        if (!result.valid()) throw sol::error(result);
        if (result.return_count() && result.get_type() != sol::type::nil) throw sol::error("non-nil pre");
        for (int i = 1; i <= n; ++i) args[i] = slots[i].get<void*>();
        slots.clear();
    };
    for (auto file : {"tests/native/pointers.lua", static_cast<const char*>(argv[first])}) {
        auto result = lua.safe_script_file(file, sol::script_pass_on_error);
        if (!result.valid()) throw sol::error(result);
    }
    return 0;
}

int main(int argc, char** argv) try {
    if (argc < 3) return 2;
    if (std::string(argv[1]) != "--smoke") return fixture(argc, argv);
    --argc;
    ++argv;
    std::map<std::string,Type> metadata;
    auto type=[&](const std::string& name) -> Type* {
        if(name.empty()) return nullptr;
        auto& t=metadata[name];
        t.name=name;
        return &t;
    };
    std::string row;
    while(std::getline(std::cin,row)) {
        if (!row.empty() && row.back()=='\r') row.pop_back();
        std::vector<std::string> c;
        std::istringstream src(row+"\t_");
        for(std::string s;std::getline(src,s,'\t');)c.push_back(s);
        c.pop_back();
        Type* t=type(c.at(1));
        if (c[0]=="T") t->parent=type(c.at(2));
        if (c[0]=="F") t->fields[c[2]]={t,type(c[3]),c[2],c[4]=="1",c[5]=="1",c.at(6)};
        if (c[0]=="M"){
            Method m{t,type(c[4]),c[2],c[3],c[5]=="1",(void*)std::stoull(c.at(6),nullptr,16),{}};
            for(size_t i=7;i<c.size();++i)m.params.push_back(type(c[i]));
            t->methods[c[3]]=m;
        }
    }
    sol::state lua;
    lua.open_libraries(sol::lib::base, sol::lib::math, sol::lib::string, sol::lib::os,
        sol::lib::table,sol::lib::package,sol::lib::utf8,sol::lib::coroutine);
    std::deque<std::tuple<Method*,sol::protected_function,sol::protected_function>> queue;
    auto o=lua.new_usertype<Object>("REManagedObject");
    auto td=lua.new_usertype<Type>("RETypeDefinition");
    td["get_full_name"]=[](Type* t){return t->name;};
    td["get_parent_type"]=[](Type* t){return t->parent;};
    td["is_enum"]=[](Type* t){return t->parent && t->parent->name=="System.Enum";};
    td["is_a"]=[](Type* t,Type* u){for(;t;t=t->parent)if(t==u)return true;return false;};
    td["get_field"]=[](Type* t,const std::string& s)->Field*{
        for(;t;t=t->parent)if(t->fields.count(s))return &t->fields.at(s);
        return nullptr;
    };
    td["get_method"]=[](Type* t,const std::string& s)->Method*{
        for(;t;t=t->parent)if(t->methods.count(s))return &t->methods.at(s);
        return nullptr;
    };
    td["get_fields"]=[](Type* t){
        std::vector<Field*> v;
        for(auto& [_,f]:t->fields)v.push_back(&f);
        return v;
    };
    td["get_methods"]=[](Type* t){
        std::vector<Method*> v;
        for(auto& [_,m]:t->methods)if(m.function)v.push_back(&m);
        return v;
    };
    auto fd=lua.new_usertype<Field>("REField");
    fd["get_name"]=[](Field* f){return f->name.c_str();};
    fd["get_type"]=[](Field* f){return f->kind;};
    fd["get_declaring_type"]=[](Field* f){return f->owner;};
    fd["is_static"]=[](Field* f){return f->stat;};
    fd["is_literal"]=[](Field* f){return f->literal;};
    fd["get_data"]=[&](Field* f,sol::object self)->sol::object{
        if (self.is<Object*>() || !f->stat || f->value.empty())return sol::make_object(lua,sol::nil);
        auto v=std::stoll(f->value);
        Type* t=f->kind;
        if(t->fields.count("value__"))t=t->fields.at("value__").kind;
        if(t->name=="System.Int32")return sol::make_object(lua,(int32_t)v);
        if(t->name=="System.UInt32")return sol::make_object(lua,(uint32_t)v);
        if(t->name=="System.SByte")return sol::make_object(lua,(int8_t)v);
        if(t->name=="System.Int16")return sol::make_object(lua,(int16_t)v);
        return sol::make_object(lua,v);
    };
    auto md=lua.new_usertype<Method>("REMethodDefinition");
    md["get_name"]=[](Method* m){return m->name.c_str();};
    md["get_return_type"]=[](Method* m){return m->result;};
    md["get_function"]=[](Method* m){return m->function;};
    md["get_declaring_type"]=[](Method* m){return m->owner;};
    md["get_num_params"]=[](Method* m){return (uint32_t)m->params.size();};
    md["get_param_types"]=[](Method* m){return m->params;};
    md["is_static"]=[](Method* m){return m->stat;};
    md["call"]=[](Method*,sol::object,sol::variadic_args){return sol::nil;};
    auto rf=lua.new_usertype<Framework>("REFramework");
    rf["get_game_name"]=[](Framework*){return "mhwilds";};
    Framework framework;
    lua["reframework"]=&framework;
    auto sdk=lua.create_named_table("sdk");
    sdk["get_tdb_version"]=[](){return 81;};
    sdk["find_type_definition"]=[&](std::string name)->Type*{
        return metadata.count(name)?&metadata.at(name):nullptr;
    };
    sdk["to_int64"]=[](void* p){return int64_t(intptr_t(p));};
    sdk["to_ptr"]=[](int64_t x){return (void*)x;};
    sdk["get_thread_context"]=[](){return (void*)uintptr_t(1);};
    sdk["is_managed_object"]=[](sol::object){return false;};
    sdk["to_managed_object"]=[](sol::object){return sol::nil;};
    sdk["get_managed_singleton"]=[](sol::object){return sol::nil;};
    sdk["hook"]=[&](Method* m, sol::protected_function pre,sol::protected_function post,sol::object){
        queue.emplace_back(m,pre,post);
    };
    auto thread=lua.create_named_table("thread");
    auto fs = lua.create_named_table("fs");
    fs["read"] = [](const std::string&) { return std::string{}; };
    fs["glob"] = [&](sol::this_state, const char*, const char*) { return lua.create_table(); };
    sol::table storage=lua.create_table();
    thread["get_hook_storage"]=[&](){return storage;};
    thread["get_id"]=[](){return uint32_t(7);};
    auto run=[&](const std::string& path) {
        auto res=lua.safe_script_file(path,sol::script_pass_on_error);
        if(!res.valid())throw sol::error(res);
    };
    run(argv[1]);
    for(int i=2;i<argc;++i) {
        auto before=queue.size();
        run(argv[i]);
        std::cout<<i-1<<" init="<<queue.size()-before<<"\n";
    }
    auto check=[](sol::protected_function_result r){
        if(!r.valid())throw sol::error(r);
    };
    check(lua["show"]());
    std::cout<<"after UI total="<<queue.size()<<"\n";
    auto args=lua.create_table();
    size_t calls=0;
    for(auto& [m,pre,post]:queue) {
        storage.clear(); args.clear();
        auto n=m->params.size()+(m->stat?3:4);
        for(size_t i=0;i<n;i++)args[i+1]=(void*)uintptr_t(i==0?1:0);
        check(pre(args));
        void* original=(void*)uintptr_t(0);
        auto result=post(original);
        if(!result.valid())throw sol::error(result);
        if(result.get<void*>()!=original)return 3;
        ++calls;
    }
    check(lua["done"]());
    std::cout<<"PASS native null callbacks="<<calls<<"\n";
    return calls==42 ? 0 : 1;
} catch(const std::exception& e) {
    std::cerr<<e.what()<<"\n";
    return 1;
}
