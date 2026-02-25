//
//#pragma once
//#include "gnode.h"
//using namespace std;
//
//class Cost {
//public:
//	float distance;
//	float factorOfCrowd;
//	float factorOfWind;
//	float cost;
//	//Cost.h should have and option for unavailable edges
//	//TODO: add potential coefficients to the cost class
//
//	GNode* nodeA;
//	GNode* nodeB;
//
//	Cost(GNode* nodeA, GNode* nodeB, float distance)
//	{
//		this->nodeA = nodeA;
//		this->nodeB = nodeB;
//		this->distance = distance;
//	}
//
//	void UpdateCost(float newCost) 
//	{
//		this->distance = newCost;
//	}
//
//	//TODO: There is a c(GNode* , GNode* ) function in the original algorithm
//	// Add that function in for when other cost variables are implemented!
//	
//	
//	//TODO: New UpdateCost function that utilizes other factors
//	// void UpdateCost(float newDistance, float newFactorOfCrowd)
//	// {
//	//		this->cost = newDistance + 0.2*newFactorOfCrowd; //0.2 is a placeholder. 
//	//														//We are to later figure out a logic to determine how other factors affect cost
//	// }
//	//
//};