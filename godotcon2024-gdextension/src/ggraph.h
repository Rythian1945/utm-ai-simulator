#pragma once
#include "glinkedlistnodes.h"
#include <math.h>
#include <algorithm>

//The graph is generated special to the simulation interface that D* is running on
//All this class does is assign connections between nodes based on proximity and id number
// therefore it requires a number for the amount of verticies to traverse when assigning connections 
// along with a proximity to determine wehter the node is close enough or not.
// These numbers differ from simulation to simulation
//Returns a whole graph ready to be used by D*
using namespace std;

class Graph
{
public:
	LinkedListNodes* listOfNodes;
	int numberOfVertices;
	float distanceForVertexConnection;
	int vertexIdDistance; //the createGrid function only traverses 30 vertecies per vertex to 
						 //minimize time spent in the linked list. Adjust this value based on
						//the sim environment
	Graph();
	Graph(LinkedListNodes* listOfNodes2, float distanceForVertexConnection2, int vertexIdDistance2)
	{
		listOfNodes = listOfNodes2;
		distanceForVertexConnection = distanceForVertexConnection2;
		vertexIdDistance = vertexIdDistance2;
		numberOfVertices = listOfNodes2->numberOfVertices;
	}

	//Assigns connections between nodes
	void createGrid(LinkedListNode* head)
	{

		LinkedListNode* tempHead = head;

		while (tempHead != nullptr)
		{
			for (int j = 0; j < numberOfVertices && tempHead != nullptr; j++)
			{
				LinkedListNode* tempFollow = tempHead->next;
				for (int i = 0; i < vertexIdDistance && tempFollow != nullptr; i++)
				{
					float d = heuristic(&tempHead->data, &tempFollow->data);
					
					if (d < distanceForVertexConnection && 
						std::find(tempHead->data.connection.begin(), tempHead->data.connection.end(), 
							&tempFollow->data) == tempHead->data.connection.end())
					{
						//cout << d << endl;
						tempFollow->data.connection.insert(&tempHead->data);
						tempHead->data.connection.insert(&tempFollow->data);
					}
					tempFollow = tempFollow->next;
				}
				tempHead = tempHead->next;
			}
		}
	}

	void printConnections(int id, Graph* graph)
	{
		GNode* a = listOfNodes->findNode(id, listOfNodes);
		std::cout << "Connections of " << a->id << std::endl;
		for (auto i : a->connection)
		{
			std::cout << "\n    " << i->id << std::endl;
		}
	}

	//Cost to get from a node to goal node but it is not edge cost! It is the distance
	float heuristic(GNode* current, GNode* goal)
	{
		return sqrt(pow((goal->location.cordX - current->location.cordX), 2)
			+ pow((goal->location.cordY - current->location.cordY), 2)
			+ pow((goal->location.cordZ - current->location.cordZ), 2)
		);
	}

	float c()
	{
		cout << "This function is under construction lol" << endl;
		return numeric_limits<float>::infinity();
	}
};