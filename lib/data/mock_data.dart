// Mock data mirroring the Needlefull Figma designs.
// Replace with Firestore streams once the backend collections are defined.

class MockOrder {
  final String id;
  final String customer;
  final String description;
  final String tag;
  final String status;
  final String time;
  final double total;
  final double paid;
  final String tailor;

  const MockOrder({
    required this.id,
    required this.customer,
    required this.description,
    required this.tag,
    required this.status,
    required this.time,
    required this.total,
    required this.paid,
    required this.tailor,
  });

  double get balance => total - paid;
}

const mockOrders = [
  MockOrder(
    id: '#1042',
    customer: 'Olivia Bennett',
    description: 'Linen suit',
    tag: 'Fitting',
    status: 'Ready',
    time: '2:00 PM',
    total: 480,
    paid: 200,
    tailor: 'Amara Okafor',
  ),
  MockOrder(
    id: '#1045',
    customer: 'Nora Adeyemi',
    description: 'Sleeve adjustment',
    tag: 'Due today',
    status: 'In progress',
    time: '5:00 PM',
    total: 320,
    paid: 320,
    tailor: 'Amara Okafor',
  ),
  MockOrder(
    id: '#1038',
    customer: 'James Wilson',
    description: 'Trouser alteration',
    tag: '',
    status: 'Ready',
    time: '4:30 PM',
    total: 180,
    paid: 180,
    tailor: 'Sofia Chen',
  ),
  MockOrder(
    id: '#1040',
    customer: 'Daniel Kim',
    description: 'Shirt remake',
    tag: '',
    status: 'Tailoring',
    time: '',
    total: 350,
    paid: 350,
    tailor: 'Leo Martins',
  ),
];

class MockTeamMember {
  final String name;
  final String role;
  final bool onShift;
  final String workload;

  const MockTeamMember({
    required this.name,
    required this.role,
    required this.onShift,
    required this.workload,
  });
}

const mockTeam = [
  MockTeamMember(
      name: 'Amara Okafor',
      role: 'Senior tailor',
      onShift: true,
      workload: '4 active orders'),
  MockTeamMember(
      name: 'Leo Martins',
      role: 'Tailor',
      onShift: true,
      workload: '8 active orders'),
  MockTeamMember(
      name: 'Sofia Chen',
      role: 'Service staff',
      onShift: true,
      workload: '6 assigned orders'),
  MockTeamMember(
      name: 'Ben Carter',
      role: 'Tailor',
      onShift: false,
      workload: '6 active orders'),
];

class MockTransaction {
  final String title;
  final String subtitle;
  final double amount; // positive = received, negative = paid out
  final String time;
  final String day;

  const MockTransaction({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.time,
    required this.day,
  });
}

const mockTransactions = [
  MockTransaction(
      title: 'Olivia Bennett',
      subtitle: 'Deposit • #1042 • Cash',
      amount: 200,
      time: '10:24 AM',
      day: 'Today, 24 Nov'),
  MockTransaction(
      title: 'City Fabrics',
      subtitle: 'Materials • Cash',
      amount: -120,
      time: '09:48 AM',
      day: 'Today, 24 Nov'),
  MockTransaction(
      title: 'James Wilson',
      subtitle: 'Final payment • #1038 • Cash',
      amount: 180,
      time: '09:12 AM',
      day: 'Today, 24 Nov'),
  MockTransaction(
      title: 'Daniel Kim',
      subtitle: 'Deposit • #1040 • Cash',
      amount: 350,
      time: '',
      day: 'Yesterday, 23 Nov'),
];

class MockConversation {
  final String name;
  final String preview;
  final String time;
  final String assignedTo;
  final String orderId;
  final int unread;

  const MockConversation({
    required this.name,
    required this.preview,
    required this.time,
    required this.assignedTo,
    required this.orderId,
    this.unread = 0,
  });
}

const mockConversations = [
  MockConversation(
      name: 'Olivia Bennett',
      preview: 'You: Absolutely, 2 PM works perfectly.',
      time: '10:26 AM',
      assignedTo: 'Amara Okafor',
      orderId: '#1042',
      unread: 2),
  MockConversation(
      name: 'Daniel Kim',
      preview: 'That fabric looks great, thank you!',
      time: '09:30 AM',
      assignedTo: 'Leo Martins',
      orderId: '#1040',
      unread: 1),
  MockConversation(
      name: 'Nora Adeyemi',
      preview: 'Can we shorten the sleeves a little?',
      time: '08:55 AM',
      assignedTo: 'Amara Okafor',
      orderId: '#1045',
      unread: 1),
  MockConversation(
      name: 'James Wilson',
      preview: 'Is my order ready for pickup?',
      time: 'Yesterday',
      assignedTo: 'Sofia Chen',
      orderId: '#1038'),
  MockConversation(
      name: 'Ethan Brooks',
      preview: 'You: Your measurements are saved.',
      time: 'Yesterday',
      assignedTo: 'Ben Carter',
      orderId: '#1031'),
];

class MockChatMessage {
  final String text;
  final String time;
  final bool isCustomer;
  final bool isSystem;

  const MockChatMessage({
    required this.text,
    required this.time,
    this.isCustomer = false,
    this.isSystem = false,
  });
}

const mockChatMessages = [
  MockChatMessage(
      text: 'Hi Olivia! Your linen suit is ready for a fitting. '
          'Are you free at 1 PM?',
      time: '10:18 AM'),
  MockChatMessage(
      text: 'Could I come in at 2 instead?', time: '10:24 AM',
      isCustomer: true),
  MockChatMessage(
      text: 'Absolutely, 2 PM works perfectly. '
          "I'll have your suit ready for you.",
      time: '10:26 AM'),
];

class MockAgendaItem {
  final String time;
  final String title;
  final String subtitle;
  final bool isBreak;

  const MockAgendaItem({
    required this.time,
    required this.title,
    required this.subtitle,
    this.isBreak = false,
  });
}

const mockAgenda = [
  MockAgendaItem(
      time: '1:00 PM',
      title: 'My break',
      subtitle: '30 min • Until 1:30 PM',
      isBreak: true),
  MockAgendaItem(
      time: '2:00 PM',
      title: 'Olivia Bennett',
      subtitle: 'Linen suit fitting • #1042 • 30 min • View appointment'),
  MockAgendaItem(
      time: '5:00 PM',
      title: 'Nora Adeyemi',
      subtitle: 'Sleeve adjustment • #1045 • Order due today'),
];
