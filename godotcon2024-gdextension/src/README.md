# Welcome to D* Lite  
D* Lite is a light-weight heuristic path-finding algorithm that is derived from A*  
You can find the specified paper at https://cdn.aaai.org/AAAI/2002/AAAI02-072.pdf   
**Dstar lite implementation v1.0**

*Consider a goal-directed robot-navigation task in unknown
terrain, where the robot always observes which of its eight
adjacent cells are traversable and then moves with cost one
to one of them. The robot starts at the start cell and has to
move to the goal cell. It always computes a shortest path
from its current cell to the goal cell under the assumption
that cells with unknown blockage status are traversable. It
then follows this path until it reaches the goal cell, in which
case it stops successfully, or it observes an untraversable
cell, in which case it recomputes a shortest path from its current cell to the goal cell.*

- from the related paper

## Before staring:  
This implementation of D* is meant to work with Unreal Engine 4.27.2 and Airsim 1.8.1 on Windows 11.
Please refer to Airsim repo for more info: https://github.com/microsoft/AirSim   
Please see this MIT course on D* path finding algorithm: https://www.youtube.com/watch?v=_4u9W1xOuts&t=416s
(I recommend watching the 5 node example instead of the whole video)

## Important terminology  
- Node      
	Point in space with g value, rgh value, id, 3D location, availability info and change info
- Edge   
	Imaginary road that connects one node to another.
- Cost   
	Cost to go from one node to another. Is a value of *edge*
- Key   
	The node graph is updated based on the keys and key list. The key list is always from-lowest-to-highest. 
The key consists of 2 keys (k1, k2) and the corresponding node.
- Path 
	The nodes the vehicle is to follow
- Graph   
	Any structure that includes nodes. Can be any shape or in any order
- Grid   
	Finely created graph with nodes on certain order, that is being with certain distance between nodes
- g value   
	Value to be followed when choosing the next node to visit
- rhs value   
	Is used to calculate g value. On end or start nodes may mean "no path availabe" when a certain value
- Heuristic  
	The element that distinguishes D* from other search algorithms. Is the directional distance from one node to another
- Air volume/Volume   
	Empty space where nodes can appear
- Layer
	Layers of air where certain vehicles can visit and certain can't
     
     
    
## How D* works   
D* can only move from one finite point to another, which we will call **node**. See the image
 below for how nodes look. Nodes hold 2 variables: **g** and **rhs**. Smallest g-valued-node is followed 
after the whole node graph is traversed by the ComputeShortestPath() function. 
   
We utilize a **key list** to update the values mentioned above. 
![Example Environment in Unreal](./img/1.png)
   
We currently have Dstar.h, Graph.h, Key.h, LinkedListNodes.h, Location.h and Node.h headers along with a Cost.h header to be implemented in the future.
Please see the mentioned files for their utilities.
   
D*'s main objective is to calculate the g and rhs points of the corresponding node. It traverses the whole graph before returning a path. 
It starts from *end* node to carve out a path. Please see the ComputeShortestPath() function for how the 
g and rhs values are updated. 
   

## Setting up the Unreal environment   
If this repo is without its relevant Unreal Engine project, below is how you may
set up a similar environment to my Blocks environement.   

The nodes are set up as NodeMesh StaticMeshactorClass in Unreal. This is some sort of a *template* to aid create nodes 
with standardized variables. A Blueprint based node grid generator uses the NodeMesh class to create the 
desired n by n environmet with incremental names/ids. The environment contains a MavlinkBroadcaaster class
to transmit node locations and node names to D* API. 

## Future work
In essence, D* doesn't use only heuristic to determine g and rhs values. 
It also uses a cost function that utilizes edge values. Edge values may
be affected by the wind or the area, the crowd, the expense to use that path etc. 
This function is crutial and is to be implemented as soon as possible.
   
   
The air volume that is to be used can be divided into pathes of air beforehand with a node in the center of the patches. 
Before making finer grids within the patches, depending on the presence of obstacles, 
we can use only the center nodes to create paths to save on memory and speed.   
   

Implement a method that will make the path into a polynomial for the quadcopter to follow more smoothly.

For more information or your questions, contact me at gokce.unlu@argela.com.tr