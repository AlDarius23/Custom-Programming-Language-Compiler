#include "SymTable.h"
#include <fstream>
#include <iostream>

vector<SymTable*> SymTable::allTables;

SymTable::SymTable(string name, SymTable* parent) {
    this->scopeName = name;
    this->parent = parent;
    allTables.push_back(this);
}

void SymTable::addVar(string type, string name, string value) {
    IdInfo info;
    info.type = type;
    info.name = name;
    info.value = value;
    info.isFunc = false;
    ids[name] = info;
}

void SymTable::addFunc(string name, string retType, vector<string> params) {
    IdInfo info;
    info.type = retType;
    info.name = name;
    info.isFunc = true;
    info.params = params;
    ids[name] = info;
}

bool SymTable::existsId(string name) {
    if (ids.find(name) != ids.end()) return true;
    if (parent != NULL) return parent->existsId(name);
    return false;
}

string SymTable::findType(string name) {
    if (ids.find(name) != ids.end()) return ids[name].type;
    if (parent != NULL) return parent->findType(name);
    return ""; 
}

SymTable* SymTable::getParent() {
    return parent;
}

string SymTable::getName() {
    return scopeName;
}

map<string, IdInfo> SymTable::getIds() {
    return ids;
}

SymTable* SymTable::getTableByName(string name) {
    for (SymTable* t : allTables) {
        if (t->scopeName == name) return t;
    }
    return NULL;
}
IdInfo* SymTable::getInfo(string name) {
    if (ids.find(name) != ids.end()) return &ids[name];
    if (parent != NULL) return parent->getInfo(name);
    return NULL;
}

bool SymTable::existsIdStrict(string name) {
    return (ids.find(name) != ids.end());
}
void printAllTables(string filename) {
    ofstream out(filename);
    
    for (SymTable* table : SymTable::allTables) {
        out << table->getName() << ":\n";
        
        map<string, IdInfo> elemente = table->getIds();
        
        for (auto x : elemente) {
            string nume = x.first;
            IdInfo info = x.second;
            out << "    "; 
            
            if (info.isFunc) {
                out << info.type << " " << info.name << "(";
                for (int i = 0; i < info.params.size(); ++i) {
                    out << info.params[i];
                    if (i < info.params.size() - 1) out << ", ";
                }
                out << ")";
            } else {
                out << info.type << " " << info.name;
                
               
            }
            out << "\n";
        }
        out << "\n"; 
    }
    out.close();
}