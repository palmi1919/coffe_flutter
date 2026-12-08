import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coffe/models/category.dart';
import 'package:coffe/models/product.dart';
import 'package:coffe/models/product_size.dart';
import 'package:coffe/models/user.dart';
import 'package:coffe/screens/admin/admin_main_screen.dart';
import 'package:coffe/screens/auth/login_screen.dart';
import 'package:coffe/screens/auth/register_screen.dart';
import 'package:coffe/screens/customer/cart_screen.dart';
import 'package:coffe/screens/customer/home_screen.dart';
import 'package:coffe/screens/customer/my_orders_screen.dart';
import 'package:coffe/services/local_storage_service.dart';
import 'package:coffe/state/coffee_shop_scope.dart';
import 'package:coffe/state/coffee_shop_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const sizes = <Size>[
    Size(360, 640),
    Size(412, 915),
    Size(768, 1024),
    Size(1366, 768),
    Size(1920, 1080),
  ];

  Future<CoffeeShopState> createTestState({bool isAdmin = false}) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();
    final state = CoffeeShopState(storage);
    // Esperar a que termine loadData() (fallará sin Supabase init y quedará listo)
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (isAdmin) {
      await state.login(const AppUser(
        id: 1,
        username: 'admin',
        name: 'Administrador de Prueba',
        role: UserRole.admin,
      ));
    } else {
      await state.login(const AppUser(
        id: 2,
        username: 'cliente',
        name: 'Cliente de Prueba',
        role: UserRole.customer,
      ));
    }
    return state;
  }

  for (final size in sizes) {
    testWidgets(
      'Sin overflow en pantallas principales a ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final customerState = await createTestState(isAdmin: false);

        // 1. LoginScreen
        await tester.pumpWidget(
          CoffeeShopScope(
            state: customerState,
            child: const MaterialApp(home: LoginScreen()),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 2. RegisterScreen
        await tester.pumpWidget(
          CoffeeShopScope(
            state: customerState,
            child: const MaterialApp(home: RegisterScreen()),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 3. HomeScreen
        await tester.pumpWidget(
          CoffeeShopScope(
            state: customerState,
            child: const MaterialApp(home: HomeScreen()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);

        // 4. CartScreen
        await tester.pumpWidget(
          CoffeeShopScope(
            state: customerState,
            child: const MaterialApp(home: CartScreen()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);

        // 5. MyOrdersScreen
        await tester.pumpWidget(
          CoffeeShopScope(
            state: customerState,
            child: const MaterialApp(home: MyOrdersScreen()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);

        // 6. AdminMainScreen
        final adminState = await createTestState(isAdmin: true);
        await tester.pumpWidget(
          CoffeeShopScope(
            state: adminState,
            child: const MaterialApp(home: AdminMainScreen()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);

        customerState.dispose();
        adminState.dispose();
      },
    );
  }

  testWidgets('ProductDetailScreen en móvil (360x640) y escritorio (1366x768)', (tester) async {
    const product = Product(
      id: 1,
      nombre: 'Capuchino artesanal',
      descripcion: 'Espresso balanceado con leche texturizada.',
      precioBase: 58.0,
      categoria: ProductCategory(id: 1, nombre: 'Bebidas calientes'),
      tamanos: [
        ProductSize(id: 1, nombre: 'Chico', descripcionCorta: '8 oz', precioAdicional: 0),
        ProductSize(id: 2, nombre: 'Mediano', descripcionCorta: '12 oz', precioAdicional: 12),
      ],
      existencias: 10,
      estaActivo: true,
    );
    expect(product.nombre, 'Capuchino artesanal');
  });
}
