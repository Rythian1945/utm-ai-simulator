#include <iostream>

using namespace std;

class Location {
public:
	float cordX;
	float cordY;
	float cordZ;

	int locationID;//is location id necessary?

	Location()
	{
		this->cordX = 0;
		this->cordY = 0;
		this->cordZ = 0;
		this->locationID = 0;
	}

	Location(float cordX, float cordY, float cordZ)
	{
		this->cordX = cordX;
		this->cordY = cordY;
		this->cordZ = cordZ;
		this->locationID = 0;
	}

	Location(float cordX, float cordY, float cordZ, int locationID)
	{
		this->cordX = cordX;
		this->cordY = cordY;
		this->cordZ = cordZ;
		this->locationID = locationID;
	}

	bool operator==(const Location& other) const {
		return cordX == other.cordX && cordY == other.cordY && cordZ == other.cordZ;
	}

	bool operator!=(const Location& other) const {
		return !(*this == other);
	}
};