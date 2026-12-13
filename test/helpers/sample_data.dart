/// Example API answers, shaped like the Postman mock server's responses.

const dashboardStatsJson = {
  'orders': {'count': 3100, 'delivery_charge': 4800},
  'finance': {
    'invoice_value': 234100,
    'pending_invoice': 122300,
    'paid_invoice_value': 678700,
    'approved_invoice': 101100,
  },
};

const orderDetailsJson = {
  'id': 'CFC0060300',
  'status': 'confirmed',
  'summary': {'cod': 250, 'weight_kg': 1, 'created_on': '2023-06-02T14:49:00'},
  'merchant': {
    'name': 'Iphone Store',
    'code': 'MC-0002',
    'pickup_address': '280, Duplication Road, Colombo',
    'origin_city': 'Nugegoda',
    'origin_warehouse': 'Trans Express',
  },
  'customer': {
    'name': 'Mr. John Deo',
    'city': 'Nugegoda',
    'email': 'john@gmail.com',
    'phone': '0777678340',
    'destination_city': 'Colombo 01',
    'destination_warehouse': 'Trans Express',
  },
  'order_history': [
    {
      'title': 'CONFIRMED',
      'subtitle': 'Collected COD Rs. 250.00. Rider: Test 09 Rider',
      'users': ['Demo Admin', 'Super Admin'],
      'avatar': 'https://i.pravatar.cc/100?img=3',
    },
  ],
  'invoice_history': [
    {
      'title': 'Approved',
      'subtitle': 'LKR 804',
      'users': ['Demo Admin', 'Super Admin'],
    },
  ],
};

const remarkJson = {
  'id': 'R1',
  'remarked_by': 'Mr. John Deo',
  'remark': 'Stock sold out',
  'remark_date': '2023-06-08T20:28:00',
  'read_by': 1,
};

const trackingJson = {
  'order_id': 'CFC0060300',
  'status': 'confirmed',
  'origin': {'name': 'Nugegoda Warehouse', 'lat': 6.8649, 'lng': 79.8997},
  'destination': {'name': 'Colombo 01', 'lat': 6.9344, 'lng': 79.8428},
  'rider': {'name': 'Test 09 Rider', 'phone': '0771234567'},
  'route': [
    [6.8649, 79.8997],
    [6.8695, 79.8920],
    [6.9344, 79.8428],
  ],
  'current_index': 1,
  'events': [
    {'title': 'Out for delivery', 'time': '2023-06-03T09:05:00'},
  ],
};
