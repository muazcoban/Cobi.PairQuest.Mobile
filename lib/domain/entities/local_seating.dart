/// How the players of a local multiplayer game share one phone.
enum LocalSeating {
  /// Two players sit face to face with the phone flat on the table between
  /// them. Player 1 reads from the bottom edge, player 2 from the top edge.
  tabletop,

  /// The phone goes from hand to hand. 3 and 4 player games always use this,
  /// because a phone has only two edges people can sit at.
  passAndPlay,
}
