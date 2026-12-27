# Builds the records shared by the access tests
module Records
  def create_user(name, role)
    User.create!(email: "#{name}@example.com", password: "password", role: role,
                 first_name: name.capitalize, last_name: "Test")
  end

  def create_vet(name)
    vet = create_user(name, "vet")
    vet.create_clinic!(clinic_name: "#{name} clinic", contact: "03-1234-5678", field: ["surgery"])
    vet
  end

  def create_pet(owner, name)
    species = Species.create!(name: "Dog")
    breed = Breed.create!(name: "Shiba", species: species)
    owner.pets.create!(name: name, dob: Date.new(2020, 1, 1), species: species, breed: breed)
  end

  def create_chat(owner, vet, pet)
    Friendship.create!(owner: owner, vet: vet, pet: pet, accepted: true)
    Chat.create!(owner: owner, vet: vet, pet: pet)
  end
end
