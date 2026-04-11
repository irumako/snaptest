class CreateSchoolClasses < ActiveRecord::Migration[8.1]
  def change
    create_table :school_classes do |t|
      t.references :teacher, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description

      t.timestamps
    end

    create_table :students do |t|
      t.references :school_class, null: false, foreign_key: true
      t.string :name, null: false

      t.timestamps
    end

    add_index :students, %i[school_class_id name], unique: true
  end
end
