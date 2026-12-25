import '../models/exchange_item.dart';
import '../models/product.dart';
import '../models/rental_item.dart';
import 'users_data.dart';

class ExchangeRentalData {
  ExchangeRentalData._();

  static final DateTime _now = DateTime.now();

  static final List<ExchangeItem> initialExchanges = [
    ExchangeItem(
      id: 'ex_01',
      name: 'JBL Go 3 Portable Bluetooth Speaker',
      description:
          'Punchy waterproof Bluetooth speaker in teal, battery gives 5 hours continuous play. Great for hostel jam sessions.',
      categoryName: 'Electronics',
      condition: ProductCondition.likeNew,
      imageUrl:
          'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=800&q=80',
      wantedInExchange: 'Running shoes (UK 9) or Badminton racket',
      notes: 'Happy to add ₹200 if the item is barely used.',
      ownerId: 'u_rohan',
      ownerName: 'Rohan Mehta',
      ownerAvatar: UsersData.byId('u_rohan').avatarUrl,
      college: 'NIT Trichy',
      postedAt: _now.subtract(const Duration(hours: 6)),
      isRecommended: true,
      status: ExchangeStatus.pending,
      offeredProductName: 'Nike Revolution 6 Running Shoes (UK 9)',
      offeredProductImage:
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600&q=80',
      requesterName: 'Dev Patel',
    ),
    ExchangeItem(
      id: 'ex_02',
      name: 'CLRS Algorithms Textbook (3rd Ed.)',
      description:
          'Hardcover textbook with clean margins and no markings. Looking to swap for another CS placement prep book.',
      categoryName: 'Engineering Books',
      condition: ProductCondition.likeNew,
      imageUrl:
          'https://images.unsplash.com/photo-1532012197267-da84d127e765?w=800&q=80',
      wantedInExchange: 'Cracking the Coding Interview or OS Galvin book',
      notes: 'Can exchange near Central Library.',
      ownerId: 'u_ananya',
      ownerName: 'Ananya Verma',
      ownerAvatar: UsersData.byId('u_ananya').avatarUrl,
      college: 'NIT Trichy',
      postedAt: _now.subtract(const Duration(days: 1)),
      isRecommended: true,
      status: ExchangeStatus.open,
    ),
    ExchangeItem(
      id: 'ex_03',
      name: 'Acoustic Guitar (Yamaha F310)',
      description:
          'Warm-sounding beginner acoustic guitar with padded gig bag and 2 picks. Strings replaced last month.',
      categoryName: 'Others',
      condition: ProductCondition.used,
      imageUrl:
          'https://images.unsplash.com/photo-1510915361894-db8b60106cb1?w=800&q=80',
      wantedInExchange: 'Hybrid bicycle or 27" monitor',
      notes: 'Value difference can be settled in person.',
      ownerId: 'u_karthik',
      ownerName: 'Karthik Nair',
      ownerAvatar: UsersData.byId('u_karthik').avatarUrl,
      college: 'NIT Trichy',
      postedAt: _now.subtract(const Duration(days: 2)),
      isRecommended: true,
      status: ExchangeStatus.open,
    ),
    ExchangeItem(
      id: 'ex_04',
      name: 'Electric Kettle 1.5L + Study Lamp',
      description:
          'Leaving hostel for semester exchange — swapping kettle and lamp combo for a sturdy laptop backpack.',
      categoryName: 'Hostel Essentials',
      condition: ProductCondition.used,
      imageUrl:
          'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=800&q=80',
      wantedInExchange: '30L+ Laptop Backpack or Wireless Earbuds',
      notes: 'Both items work reliably.',
      ownerId: 'u_sneha',
      ownerName: 'Sneha Kulkarni',
      ownerAvatar: UsersData.byId('u_sneha').avatarUrl,
      college: 'NIT Trichy',
      postedAt: _now.subtract(const Duration(days: 3)),
      status: ExchangeStatus.open,
    ),
    ExchangeItem(
      id: 'ex_05',
      name: 'Casio fx-991MS Scientific Calculator',
      description:
          'Well-maintained scientific calculator ready for semester exams.',
      categoryName: 'Calculators',
      condition: ProductCondition.used,
      imageUrl:
          'https://images.unsplash.com/photo-1611125832047-1d7ad1e8e48f?w=800&q=80',
      wantedInExchange: 'Engineering Drawing Mini-Drafter',
      notes: 'Even swap preferred.',
      ownerId: 'u_priya',
      ownerName: 'Priya Iyer',
      ownerAvatar: UsersData.byId('u_priya').avatarUrl,
      college: 'NIT Trichy',
      postedAt: _now.subtract(const Duration(days: 4)),
      status: ExchangeStatus.open,
    ),
  ];

  static final List<RentalItem> initialRentals = [
    RentalItem(
      id: 'r_01',
      name: 'Casio fx-991EX ClassWiz Calculator',
      description:
          'Perfect for mid-semester and end-semester exams. Return with slide cover intact.',
      categoryName: 'Calculators',
      type: RentalType.rent,
      pricePerDay: 30,
      securityDeposit: 200,
      availableDuration: '1–14 days',
      terms: 'Return within 24h of exam completion. Deposit refunded immediately on check.',
      condition: ProductCondition.likeNew,
      imageUrl:
          'https://images.unsplash.com/photo-1611125832047-1d7ad1e8e48f?w=800&q=80',
      ownerId: 'u_priya',
      ownerName: 'Priya Iyer',
      ownerAvatar: UsersData.byId('u_priya').avatarUrl,
      college: 'NIT Trichy',
      rating: 4.9,
      isRecommended: true,
    ),
    RentalItem(
      id: 'r_02',
      name: 'Arduino Uno R3 & Sensor Lab Kit',
      description:
          'Complete IoT hackathon kit with breadboard, jumper wires, ultrasonic, DHT11, and OLED display.',
      categoryName: 'Lab Equipment',
      type: RentalType.rent,
      pricePerDay: 80,
      securityDeposit: 500,
      availableDuration: '1–10 days',
      terms: 'Please keep all components counted in the organizer box. Damaged sensors charged at cost.',
      condition: ProductCondition.likeNew,
      imageUrl:
          'https://images.unsplash.com/photo-1553406830-ef2513450d76?w=800&q=80',
      ownerId: 'u_rohan',
      ownerName: 'Rohan Mehta',
      ownerAvatar: UsersData.byId('u_rohan').avatarUrl,
      college: 'NIT Trichy',
      rating: 4.9,
      isRecommended: true,
    ),
    RentalItem(
      id: 'r_03',
      name: 'Canon EOS 1500D DSLR Camera',
      description:
          'Great for fest photography, club shoots, and farewell trips. Comes with 18–55mm kit lens and 64GB SD card.',
      categoryName: 'Electronics',
      type: RentalType.rent,
      pricePerDay: 350,
      securityDeposit: 1500,
      availableDuration: '1–5 days',
      terms: 'Student ID required at pickup. Handle lens cap and strap carefully.',
      condition: ProductCondition.likeNew,
      imageUrl:
          'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=800&q=80',
      ownerId: 'u_karthik',
      ownerName: 'Karthik Nair',
      ownerAvatar: UsersData.byId('u_karthik').avatarUrl,
      college: 'NIT Trichy',
      rating: 4.8,
      isRecommended: true,
    ),
    RentalItem(
      id: 'r_04',
      name: 'GATE CS Complete Book Set (6 Vols)',
      description:
          'Borrow for a semester or exam sprint. Covers Algo, OS, DBMS, CN, TOC, and Discrete Math.',
      categoryName: 'Books',
      type: RentalType.borrow,
      pricePerDay: 0,
      securityDeposit: 300,
      availableDuration: 'Up to 30 days',
      terms: 'Free to borrow for juniors! Please no pen markings or highlighting.',
      condition: ProductCondition.used,
      imageUrl:
          'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=800&q=80',
      ownerId: 'u_ananya',
      ownerName: 'Ananya Verma',
      ownerAvatar: UsersData.byId('u_ananya').avatarUrl,
      college: 'NIT Trichy',
      rating: 5.0,
      isRecommended: true,
    ),
    RentalItem(
      id: 'r_05',
      name: 'Yonex Badminton Rackets (Pair) + Shuttles',
      description:
          'Borrow a pair of lightweight rackets for evening matches or hostel tournaments.',
      categoryName: 'Sports Equipment',
      type: RentalType.borrow,
      pricePerDay: 0,
      securityDeposit: 150,
      availableDuration: '1–3 days',
      terms: 'Return clean to Amber Hostel Block B before 10 PM.',
      condition: ProductCondition.used,
      imageUrl:
          'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?w=800&q=80',
      ownerId: 'u_dev',
      ownerName: 'Dev Patel',
      ownerAvatar: UsersData.byId('u_dev').avatarUrl,
      college: 'NIT Trichy',
      rating: 4.6,
    ),
    RentalItem(
      id: 'r_06',
      name: 'White Cotton Lab Coat (Size M & L)',
      description:
          'Forgot your lab coat before a practical? Borrow for a day or rent for a week.',
      categoryName: 'Lab Equipment',
      type: RentalType.borrow,
      pricePerDay: 0,
      securityDeposit: 100,
      availableDuration: '1–7 days',
      terms: 'Return washed if used for chemical labs.',
      condition: ProductCondition.likeNew,
      imageUrl:
          'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800&q=80',
      ownerId: 'u_sneha',
      ownerName: 'Sneha Kulkarni',
      ownerAvatar: UsersData.byId('u_sneha').avatarUrl,
      college: 'NIT Trichy',
      rating: 4.9,
    ),
  ];
}
