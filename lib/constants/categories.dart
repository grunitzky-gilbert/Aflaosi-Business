
import 'package:equatable/equatable.dart';

class categories_model extends Equatable{

  final List<String> list_of_main_categorie=['Services','Books_Stationery','Art_Handmade','Musical_Instruments','Baby_Kids','Food_Beverages','Sports_Outdoors','Beauty_Health','Home_Garden','Electronics','Fashion'];
  final List<String> sub_list_of_electronics=["Laptops","Accessories & Supplies for Electronics", "Computer Accessories","Computer Hardware" ,"Computer Monitor","Headphones","TV & DVD Equipment", "Audio & Music Equipment", "Home Appliances",  "Cameras & Photography", "Game Consoles & Video Games", "Networking & Internet", "Office Equipment", "Health & Beauty Electronics", "Car Electronics & GPS", "Smart Home & Security"];
  final List<String> sub_list_of_fashion=['Clothing','Shoes','Accessories','Jewelry','Watches','Bags'];
  final List<String> sub_list_of_Home_Garden=['Furniture','Decor','Kitchenware','Appliances'];
  final List<String> sub_list_of_Sports_Outdoors=['Fitness_equipment','Sports_gear','Outdoor_gear','Bicycles'];

 final List<String> sub_list_of_Beauty_Health=['Skincare','Haircare','Makeup','Wellness'];
  final List<String> sub_list_of_Food_Beverages=[
  "Banku",
  "Kenkey",
  "Fufu",
  "Tuo Zaafi",
  "Kokonte",
  "Ampesi",
  "Rice Balls",
  "Boiled Yam",
  "Boiled Plantain",
  "Boiled Cassava",
  "Boiled Cocoyam",
  "Fried Plantain",
  "Kelewele",

  "Light Soup",
  "Palm Nut Soup",
  "Groundnut Soup",
  "Okro Soup",
  "Kontomire Stew",
  "Garden Egg Stew",
  "Ayoyo Soup",
  "Egusi Soup",
  "Palm Oil Stew",

  "Jollof Rice",
  "Fried Rice",
  "Plain Rice",
  "Waakye",
  "Rice and Stew",
  "Rice and Beans",
  "Coconut Rice",
  "Spaghetti",
  "Macaroni",
  "Noodles",

  "Fried Fish",
  "Grilled Fish",
  "Smoked Fish",
  "Salted Fish",
  "Chicken",
  "Grilled Chicken",
  "Fried Chicken",
  "Beef",
  "Goat Meat",
  "Lamb Meat",
  "Pork",
  "Cow Feet",
  "Cow Skin",
  "Snails",
  "Crab",
  "Shrimps",
  "Boiled Eggs",
  "Fried Eggs",

  "Chinchinga",
  "Kebab",
  "Fried Yam",
  "Meat Pie",
  "Sausage Roll",
  "Burger",
  "Pizza",
  "Shawarma",
  "Hot Dog",
  "Sandwich",
  "Wrap",
  "French Fries",
  "Chips",

  "Puff Puff",
  "Bofrot",
  "Koose",
  "Beans Cake",
  "Spring Roll",
  "Samosa",
  "Popcorn",
  "Groundnuts",
  "Roasted Groundnuts",
  "Tiger Nuts",
  "Biscuits",

  "Salads",
  "Vegan Meals",
  "Vegetarian Meals",
  "Keto Meals",
  "Low Carb Meals",
  "Gluten Free Meals",
  "Diabetic Friendly Meals",

  "Cakes",
  "Cupcakes",
  "Doughnuts",
  "Ice Cream",
  "Puddings",
  "Chocolates",
  "Custard",
  "Fruit Salad",
  "Candies",

  "Mango",
  "Pineapple",
  "Banana",
  "Apple",
  "Orange",
  "Watermelon",
  "Pawpaw",
  "Avocado",
  "Coconut",
  "Grapes",

  "Soft Drinks",
  "Cola Drinks",
  "Malt Drinks",
  "Energy Drinks",
  "Bottled Water",
  "Sparkling Water",

  "Fruit Juice",
  "Fresh Juice",
  "Smoothies",
  "Milkshakes",

  "Tea",
  "Coffee",
  "Cocoa Drink",
  "Hot Chocolate",

  "Sobolo",
  "Pito",
  "Palm Wine",
  "Asaana",
  "Brukina",
  "Lamugin",
  "Coconut Water",
  "Millet Drink",

  "Kids Meals",
  "Family Packs",
  "Combo Meals",
  "Party Platters",
  "BBQ Platters",
  "Mixed Platters"
];
  final List<String> sub_list_of_Baby_Kids=['Toys','Clothing','Baby_care','Kids_accessories'];
  final List<String> sub_list_of_Musical_Instruments=['Guitars','Keyboards','Drums','Wind_instruments'];
  final List<String> sub_list_of_Art_Handmade=['Paintings','Sculptures','Handmade_crafts','Art_supplies'];
  
  final List<String> sub_list_of_phones_and_tables=['Phones','Tablets','Smartwatches and Trackers','Accessories'];


  List<String> get_main(){
    return list_of_main_categorie;
  }
  List<String> get_main_Beauty_Health(){
    return sub_list_of_Beauty_Health;
  }
  List<String> get_main_Food_Beverages(){
    return sub_list_of_Food_Beverages;
  }
  List<String> get_main_Baby_Kids(){
    return sub_list_of_Baby_Kids;
  }
  List<String> get_main_Musical_Instruments(){
    return sub_list_of_Musical_Instruments;
  }
  List<String> get_main_Art_Handmade(){
    return sub_list_of_Art_Handmade;
  }

  List<String> get_main_categoris(){
    return list_of_main_categorie;
  }
  List<String> get_main_electronics(){
    return sub_list_of_electronics;
  }
  List<String> get_main_fashion(){
    return sub_list_of_fashion;
  }
  List<String> get_main_Home_Garden(){
    return sub_list_of_Home_Garden;
  }
  List<String> get_main_Sports_Outdoors(){
    return sub_list_of_Sports_Outdoors;
  }

  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();

}