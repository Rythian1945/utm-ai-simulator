#include "gdstar.h"
#include <chrono>
#include <cstdlib>
#include <ctime>

#include <godot_cpp/classes/node3d.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/utility_functions.hpp>

using namespace godot;

class GMain : public Node {
    GDCLASS(GMain, Node);
protected:
    static void _bind_methods() {
    ClassDB::bind_method(
        D_METHOD("set_distanceForVertexConnection", "value"),
        &GMain::set_distanceForVertexConnection
    );

    ClassDB::bind_method(
        D_METHOD("get_distanceForVertexConnection"),
        &GMain::get_distanceForVertexConnection
    );

    ADD_PROPERTY(
        PropertyInfo(Variant::FLOAT, "distanceForVertexConnection"),
        "set_distanceForVertexConnection",
        "get_distanceForVertexConnection"
    );

    ClassDB::bind_method(
        D_METHOD("set_vertexIdDistance", "value"),
        &GMain::set_vertexIdDistance
    );

    ClassDB::bind_method(
        D_METHOD("get_vertexIdDistance"),
        &GMain::get_vertexIdDistance
    );

    ADD_PROPERTY(
        PropertyInfo(Variant::FLOAT, "vertexIdDistance"),
        "set_vertexIdDistance",
        "get_vertexIdDistance"
    );

    ClassDB::bind_method(
        D_METHOD("set_startID", "value"),
        &GMain::set_startID
    );

    ClassDB::bind_method(
        D_METHOD("get_startID"),
        &GMain::get_startID
    );

    ADD_PROPERTY(
        PropertyInfo(Variant::FLOAT, "startID"),
        "set_startID",
        "get_startID"
    );

    ClassDB::bind_method(
        D_METHOD("set_endID", "value"),
        &GMain::set_endID
    );

    ClassDB::bind_method(
        D_METHOD("get_endID"),
        &GMain::get_endID
    );

    ADD_PROPERTY(
        PropertyInfo(Variant::FLOAT, "endID"),
        "set_endID",
        "get_endID"
    );
}
public:

    float distanceForVertexConnection;
    int vertexIdDistance;
    int startID;
    int endID;

    void play() {
        LinkedListNodes* listOfNodes = new LinkedListNodes();

        listOfNodes->mixTheMap(listOfNodes);

        Graph graph(listOfNodes, distanceForVertexConnection, vertexIdDistance);
        graph.createGrid(listOfNodes->head);

        Dstar dstar(&graph, startID, endID, listOfNodes);

        dstar.Main();

    }

    void set_distanceForVertexConnection(float _distanceForVertexConnection) {distanceForVertexConnection = _distanceForVertexConnection;}
    float get_distanceForVertexConnection() {return distanceForVertexConnection;}
    void set_vertexIdDistance(int _vertexIdDistance) {vertexIdDistance = _vertexIdDistance;}
    int get_vertexIdDistance() {return vertexIdDistance;}
    void set_startID(int _startID) {startID = _startID;}
    int get_startID() {return startID;}
    void set_endID(int _endID) {endID = _endID;}
    int get_endID() {return endID;}

    GMain()
    {
        distanceForVertexConnection = 0;
        vertexIdDistance = 0;
        startID = 0;
        endID = 0;
    }

    void _ready() {
        UtilityFunctions::print("GMain is alive");
    }
};