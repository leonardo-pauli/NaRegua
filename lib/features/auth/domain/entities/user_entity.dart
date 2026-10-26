import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String uid;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? photoUrl;
  final String role; // 'client' ou 'barber'

  const UserEntity({
    required this.uid,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.photoUrl,
    this.role = 'client',
  });

  String get displayName =>
      name.trim().isNotEmpty ? name : (phoneNumber ?? 'Cliente');

  @override
  List<Object?> get props => [uid, name, email, phoneNumber, photoUrl, role];
}
