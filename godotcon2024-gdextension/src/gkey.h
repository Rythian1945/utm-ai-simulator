#pragma once
#include "gnode.h"
#include <cmath>

using namespace std;

class Keyvalue
{
public:
	float k1;
	float k2;
	GNode* node;//GNode(int id, float g, float rhs, bool nodeAvailable, Location* location)

	Keyvalue() : k1(0), k2(0) {}
	Keyvalue(float temp_k1, float temp_k2, GNode* temp_node)
	{
		k1 = temp_k1;
		k2 = temp_k2;
		node = temp_node;
	}

	bool operator==(const Keyvalue* a)
	{
		if (this->k1 == a->k1 && this->k2 == a->k2 && this->node == a->node)
			return true;
		else
			return false;
	}

	bool operator!=(const Keyvalue* a)
	{
		if (this->k1 != a->k1 || this->k2 != a->k2 || this->node != a->node)
			return true;
		else
			return false;
	}

	inline bool Approx(float x, float y, float epsilon = 1e-5f) const  {
		return std::fabs(x - y) < epsilon;
	}

	bool operator>(const Keyvalue& a)const
	{
		if (this->k1 > a.k1 || Approx(this->k1, a.k1) && this->k2 > a.k2)
			return true;
		else
			return false;
	}

	bool operator<(const Keyvalue& a) const
	{
		if (k1 != a.k1)      // compare k1 first
			return k1 < a.k1;
		return k2 < a.k2;    // then k2 if k1 is equal
	}

	void PrintKey() const
	{
		std::cout << "Keyvalue 1: " << this->k1 << "Keyvalue 2: " << this->k2  <<
			"GNode ID: " << this->node->id << std::endl;
	}

};

