package com.boutique.shot_api.repository;

import com.boutique.shot_api.model.Categorie;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Optional;

@Repository
public interface CategorieRepository extends JpaRepository<Categorie, Long> {

    // Trouver une catégorie par son nom
    Optional<Categorie> findByNom(String nom);

    // Vérifier si une catégorie existe avec ce nom
    boolean existsByNom(String nom);
}
