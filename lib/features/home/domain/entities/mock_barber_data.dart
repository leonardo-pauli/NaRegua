import 'barber_shop.dart';
import 'barber_service.dart';
import 'team_member.dart';
import 'barber_review.dart';

final BarberShop mockBarberShop = BarberShop(
  id: '1',
  name: 'Master piece Barbershop',
  subtitle: 'Haircut styling',
  imageUrl:
      'https://images.unsplash.com/photo-1534723452862-4c874018d66d?q=80&w=400&auto=format&fit=crop',
  address: 'Jogja Expo Centre',
  distance: '2 km',
  rating: 5.0,
  reviewsCount: 24,
  isOpen: true,
  aboutText:
      'Na Masterpiece Barbershop, nossa equipe dedicada de barbeiros habilidosos são verdadeiros artistas em sua profissão, transformando seu cabelo, e criando a melhor experiência para você.',
  weekdayHours: '09:00 am - 08:00 pm',
  weekendHours: '09:00 am - 09:00 pm',
  isSoloBarber: true,
  team: [
    TeamMember(
      id: 't1',
      name: 'Luther Hammes',
      role: 'Especialista em Corte',
      rating: 5.0,
      imageUrl: 'https://i.pravatar.cc/150?img=11',
    ),
    TeamMember(
      id: 't2',
      name: 'Emanuel Bernier',
      role: 'Especialista em Coloração',
      rating: 4.5,
      imageUrl: 'https://i.pravatar.cc/150?img=12',
    ),
    TeamMember(
      id: 't3',
      name: 'Karl Vandervort',
      role: 'Especialista em Tratamento',
      rating: 4.5,
      imageUrl: 'https://i.pravatar.cc/150?img=13',
    ),
  ],
  services: [
    BarberService(
      id: 's1',
      name: 'Corte básico',
      description: 'Corte básico & vitamina',
      price: 20.0,
      imageUrl:
          'https://images.unsplash.com/photo-1599351431202-1e0f0137899a?w=150&q=80',
    ),
    BarberService(
      id: 's2',
      name: 'Corte infantil',
      description: 'Corte especial infantil',
      price: 15.0,
      imageUrl:
          'https://images.unsplash.com/photo-1622286342621-4bd786c2447c?w=150&q=80',
    ),
    BarberService(
      id: 's3',
      name: 'Coloração',
      description: 'Tratamento com coloração',
      price: 30.0,
      imageUrl:
          'https://images.unsplash.com/photo-1527799820374-dcf8d9d4a388?w=150&q=80',
    ),
    BarberService(
      id: 's4',
      name: 'Tratamento capilar',
      description: 'Tratamento completo especial',
      price: 10.0,
      imageUrl:
          'https://images.unsplash.com/photo-1517832606299-7ae9b620a186?w=150&q=80',
    ),
    BarberService(
      id: 's5',
      name: 'Massagem especial',
      description: 'Massagem adicional',
      price: 10.0,
      imageUrl:
          'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=150&q=80',
    ),
  ],
  reviews: [
    BarberReview(
      id: 'r1',
      authorName: 'Alan Cartwright',
      rating: 4.0,
      comment:
          'Ótimo atendimento, recomendo para quem procura uma boa barbearia.',
      authorImageUrl: 'https://i.pravatar.cc/150?img=11',
    ),
    BarberReview(
      id: 'r2',
      authorName: 'Robert Gleichner',
      rating: 5.0,
      comment:
          'O lugar não é muito longe e o resultado do corte foi muito bom.',
      authorImageUrl: 'https://i.pravatar.cc/150?img=12',
    ),
    BarberReview(
      id: 'r3',
      authorName: 'Sergio Wilderman',
      rating: 4.0,
      comment: 'Preço bem acessível e o serviço é bom, estou muito satisfeito.',
      authorImageUrl: 'https://i.pravatar.cc/150?img=13',
    ),
    BarberReview(
      id: 'r4',
      authorName: 'Miss Erik VonRueden',
      rating: 5.0,
      comment:
          'O estilo de corte aqui acompanha as tendências, gostei bastante do serviço.',
      authorImageUrl: 'https://i.pravatar.cc/150?img=14',
    ),
  ],
  availableTimeSlots: [
    '08:00',
    '09:30',
    '10:00',
    '11:30',
    '13:00',
    '14:30',
    '15:00',
    '16:30',
    '17:00',
  ],
);
