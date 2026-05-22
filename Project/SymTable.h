#ifndef SYMTABLE_H
#define SYMTABLE_H

#include <string>
#include <map>
#include <vector>

using namespace std;

struct IdInfo {
    string type;
    string name;
    string value;          
    bool isFunc;           
    vector<string> params; 
};

class SymTable {
    map<string, IdInfo> ids;
    SymTable* parent;
    string scopeName;

public:
    static vector<SymTable*> allTables;

    SymTable(string name, SymTable* parent = NULL);
    
    void addVar(string type, string name, string value = "");
    void addFunc(string name, string retType, vector<string> params);
    
    bool existsId(string name);
    string findType(string name);
    SymTable* getParent();
    string getName(); 
    map<string, IdInfo> getIds();
    static SymTable* getTableByName(string name);
    IdInfo* getInfo(string name);
    bool existsIdStrict(string name);
};

void printAllTables(string filename);

#endif