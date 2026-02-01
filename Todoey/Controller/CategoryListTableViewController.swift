//
//  CategoryListTableViewController.swift
//  Todoey
//
//  Created by uma kumari on 25/01/26.
//  Copyright © 2026 App Brewery. All rights reserved.
//

import UIKit
import CoreData
//import SwipeCellKit

class CategoryListTableViewController: UITableViewController {
    
    var categoryArray = [CategoryEntity]()
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    
    override func viewDidLoad() {
        super.viewDidLoad()

//       loadCategory()
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return categoryArray.count
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryItemCell", for: indexPath)
        
        let item = categoryArray[indexPath.row]
        
        cell.textLabel?.text = item.name
        
       // cell.accessoryType = item.done==true ? .checkmark : .none
    
        return cell
    }

    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        performSegue(withIdentifier: "goToItems", sender: self)
        
        
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        let des = segue.destination as! TodoListViewController
        if let indexPath = tableView.indexPathForSelectedRow {
            des.selectedCategory = categoryArray[indexPath.row]
        }
    }
    
    @IBAction func addButtonPressed(_ sender: UIBarButtonItem) {
        var txtField = UITextField()
        let alert = UIAlertController(title: "Add New Category", message: "", preferredStyle: .alert)
        let action = UIAlertAction(title: "Add", style: .default) { han in
            
            let newItem = CategoryEntity(context: self.context)
            
            newItem.name = txtField.text!

            self.categoryArray.append(newItem)
          
            self.saveCategory()
         
            self.tableView.reloadData()
            
        }
        alert.addTextField { alertTextFiled in
            alertTextFiled.placeholder = "Create new category"
            txtField = alertTextFiled
            
        }
        alert.addAction(action)
        present(alert, animated: true, completion: nil)
    }
    
    func saveCategory(){
        do {
            try context.save()
        } catch {
            print(error)
        }
        
        self.tableView.reloadData()
    }
    
    func loadCategory(with request: NSFetchRequest<CategoryEntity> = CategoryEntity.fetchRequest()){
       
        do {
          categoryArray = try context.fetch(request)
        }catch{
            print(error)
        }
    tableView.reloadData()
    }

}
