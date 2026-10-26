import 'barber_shop.dart';
import 'barber_service.dart';
import 'team_member.dart';
import 'barber_review.dart';

final BarberShop mockBarberShop = BarberShop(
  id: '1',
  name: 'Barbearia Na Régua Prime',
  subtitle: 'Cortes & Estilo Masculino',
  imageUrl:
      'https://images.unsplash.com/photo-1534723452862-4c874018d66d?q=80&w=400&auto=format&fit=crop',
  address: 'Av. Paulista, 1000 - Bela Vista, São Paulo',
  distance: '2 km',
  rating: 5.0,
  reviewsCount: 24,
  isOpen: true,
  aboutText:
      'Na Barbearia Na Régua Prime, nossa equipe de barbeiros experientes transforma seu visual com os melhores cortes, barba alinhada e um atendimento de excelência.',
  weekdayHours: '09:00 - 20:00',
  weekendHours: '09:00 - 19:00',
  isSoloBarber: true,
  team: [
    TeamMember(
      id: 't1',
      name: 'Lucas Silva',
      role: 'Especialista em Corte',
      rating: 5.0,
      imageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=200&auto=format&fit=crop',
    ),
    TeamMember(
      id: 't2',
      name: 'Gabriel Oliveira',
      role: 'Especialista em Barba & Coloração',
      rating: 4.8,
      imageUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=200&auto=format&fit=crop',
    ),
    TeamMember(
      id: 't3',
      name: 'Matheus Santos',
      role: 'Especialista em Tratamento',
      rating: 4.7,
      imageUrl: 'https://images.unsplash.com/photo-1492562080023-ab3db95bfbce?q=80&w=200&auto=format&fit=crop',
    ),
  ],
  services: [
    BarberService(
      id: 's1',
      name: 'Corte Degradê / Na Régua',
      description: 'Corte moderno com acabamento e finalização',
      price: 45.0,
      imageUrl:
          'https://images.unsplash.com/photo-1599351431202-1e0f0137899a?w=150&q=80',
    ),
    BarberService(
      id: 's2',
      name: 'Barba Completa',
      description: 'Alinhamento com toalha quente e pós-barba',
      price: 35.0,
      imageUrl:
          'https://images.unsplash.com/photo-1622286342621-4bd786c2447c?w=150&q=80',
    ),
    BarberService(
      id: 's3',
      name: 'Combo Cabelo + Barba',
      description: 'Corte completo e barba com hidratação',
      price: 70.0,
      imageUrl:
          'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=150&q=80',
    ),
    BarberService(
      id: 's4',
      name: 'Tratamento Capilar & Hidratação',
      description: 'Revitalização e nutrição dos fios',
      price: 40.0,
      imageUrl:
          'https://images.unsplash.com/photo-1517832606299-7ae9b620a186?w=150&q=80',
    ),
    BarberService(
      id: 's5',
      name: 'Corte Infantil',
      description: 'Atendimento especial e paciente para crianças',
      price: 40.0,
      imageUrl:
          'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=150&q=80',
    ),
  ],
  reviews: [
    BarberReview(
      id: 'r1',
      authorName: 'Alan Cardoso',
      rating: 5.0,
      comment:
          'Excelente atendimento! Corte na régua perfeito e ambiente acolhedor.',
      authorImageUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?q=80&w=200&auto=format&fit=crop',
    ),
    BarberReview(
      id: 'r2',
      authorName: 'Roberto Guimarães',
      rating: 5.0,
      comment:
          'Profissionais de primeira linha. Sempre saio satisfeito com a barba alinhada.',
      authorImageUrl: 'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?q=80&w=200&auto=format&fit=crop',
    ),
    BarberReview(
      id: 'r3',
      authorName: 'Sérgio Ramos',
      rating: 4.8,
      comment: 'Ótima localização, atendimento pontual e preço muito justo.',
      authorImageUrl: 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?q=80&w=200&auto=format&fit=crop',
    ),
    BarberReview(
      id: 'r4',
      authorName: 'Eric Fernandes',
      rating: 5.0,
      comment:
          'Melhor barbearia da região! O degradê navalhado ficou impecável.',
      authorImageUrl: 'https://images.unsplash.com/photo-1501196354995-cbb51c65aaea?q=80&w=200&auto=format&fit=crop',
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
