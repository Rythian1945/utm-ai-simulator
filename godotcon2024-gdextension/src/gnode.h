#pragma once
#include "glocation.h"
#include "gcost.h"
#include <limits>
#include <set>

#include <godot_cpp/classes/node3d.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/utility_functions.hpp>

using namespace godot;

class GNode : public Node3D {
    GDCLASS(GNode, Node3D);
public:
    int id;
	
	float g;
	float rhs;

	bool nodeChanged;
	bool nodeAvailable;

    //TODO: This pointer may couse trouble
    std::set <GNode*> connection;//A list of all connections (doubly)

	//set<GCost> costs;//A sorted list of edge costs per node

	Location location;//Location(float cordX, float cordY, float cordZ)
protected:
    static void _bind_methods() {
        ClassDB::bind_method(D_METHOD("getG"), &GNode::getG);
        ClassDB::bind_method(D_METHOD("getID"), &GNode::getID);
        ClassDB::bind_method(D_METHOD("getRHS"), &GNode::getRHS);
        ClassDB::bind_method(D_METHOD("getAvailable"), &GNode::getAvailable);
        ClassDB::bind_method(D_METHOD("getChanged"), &GNode::getChanged);

        PropertyInfo info_id(Variant::INT, "id", PROPERTY_HINT_NONE, "", PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_READ_ONLY);
        ClassDB::add_property("GNode", info_id, "", "getID");
        PropertyInfo info_rhs(Variant::FLOAT, "rhs", PROPERTY_HINT_NONE, "", PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_READ_ONLY);
        ClassDB::add_property("GNode", info_rhs, "", "getRHS");
        PropertyInfo info_g(Variant::FLOAT, "g", PROPERTY_HINT_NONE, "", PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_READ_ONLY);
        ClassDB::add_property("GNode", info_g, "", "getG");
        PropertyInfo info_available(Variant::FLOAT, "nodeAvailable", PROPERTY_HINT_NONE, "", PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_READ_ONLY);
        ClassDB::add_property("GNode", info_available, "", "getAvailable");
        PropertyInfo info_changed(Variant::FLOAT, "nodeChanged", PROPERTY_HINT_NONE, "", PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_READ_ONLY);
        ClassDB::add_property("GNode", info_changed, "", "getChanged");

        ClassDB::bind_method(D_METHOD("_ready"), &GNode::_ready);
    }

public:
    GNode()
    {
        this->id = 0;
		this->g = std::numeric_limits<float>::infinity();
		this->rhs = std::numeric_limits<float>::infinity();

		this->nodeChanged = false;
		this->nodeAvailable = true;
    }

    GNode(int id, Location location)//First auto initialization
	{
		this->id = id;
		this->g = std::numeric_limits<float>::infinity();
		this->rhs = std::numeric_limits<float>::infinity();
		
		this->nodeChanged = false;
		this->nodeAvailable = true;


		this->location = location;

	}

    GNode(int id, float g, float rhs, bool nodeAvailable, Location location)
	{
		this->id = id;
		this->g = g;
		this->rhs = rhs;

		this->nodeChanged = false;
		this->nodeAvailable = nodeAvailable;


		this->location = location;
	}

	bool operator==(const GNode& a)
	{
		if (this->location == a.location && this->id == a.id)
			return true;
		else
			return false;
	}

	bool operator!=(const GNode& a)
	{
		if (this->location != a.location || this->id != a.id)
			return true;
		else
			return false;
	}

    //TODO: To make sure the path is recalculated in main, 
	// implement a 'Recalculate' method whereever this function is executed
	void ToggleAvailabilityofNode()
	{
		this->nodeAvailable != this->nodeAvailable;
		this->nodeChanged != this->nodeChanged;
	}

    float getG() const {return g;}
    int getID() const {return id;}
    float getRHS() const {return rhs;}
    bool getAvailable() const {return nodeAvailable;}
    bool getChanged() const {return nodeChanged;}

    void _ready() {
        UtilityFunctions::print("GNode is alive");
    }
};