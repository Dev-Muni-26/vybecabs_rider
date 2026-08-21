enum AuthStatus { unknown, authenticated, unauthenticated, loading, error }

enum RideStatus {
  idle, 
  dropSelected, 
  findingDriver, 
  driverAssigned, 
  enRouteToPickup, 
  driverArrived, 
  tripInProgress, 
  tripCompleted, 
}