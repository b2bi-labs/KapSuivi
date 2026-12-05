// Fine couche C autour de Hunspell (C++), appelée par dart:ffi.
//
// Toutes les fonctions sont `extern "C"`, ne laissent jamais passer une
// exception C++ et n'écrivent rien en dehors de la mémoire de l'appelant,
// sauf la chaîne renvoyée par `kap_hunspell_suggere` (à libérer avec
// `kap_hunspell_liberer`).

#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

#include "hunspell/hunspell.hxx"

#if defined(_WIN32)
#define KAP_EXPORT extern "C" __declspec(dllexport)
#else
#define KAP_EXPORT extern "C" __attribute__((visibility("default"))) __attribute__((used))
#endif

// Crée un correcteur à partir d'un fichier .aff et d'un fichier .dic (UTF-8).
// Renvoie NULL en cas d'échec.
KAP_EXPORT void* kap_hunspell_creer(const char* aff, const char* dic) {
  try {
    if (aff == nullptr || dic == nullptr) return nullptr;
    return new Hunspell(aff, dic);
  } catch (...) {
    return nullptr;
  }
}

KAP_EXPORT void kap_hunspell_detruire(void* h) {
  try {
    delete static_cast<Hunspell*>(h);
  } catch (...) {
  }
}

// 1 si le mot est correct, 0 sinon.
KAP_EXPORT int kap_hunspell_valide(void* h, const char* mot) {
  try {
    if (h == nullptr || mot == nullptr) return 1;
    return static_cast<Hunspell*>(h)->spell(std::string(mot)) ? 1 : 0;
  } catch (...) {
    return 1;  // En cas de doute, ne pas souligner.
  }
}

// Suggestions séparées par '\n' (au plus `max`). Chaîne allouée par malloc,
// à libérer avec `kap_hunspell_liberer`. NULL en cas d'échec.
KAP_EXPORT char* kap_hunspell_suggere(void* h, const char* mot, int max) {
  try {
    if (h == nullptr || mot == nullptr) return nullptr;
    std::vector<std::string> liste =
        static_cast<Hunspell*>(h)->suggest(std::string(mot));
    std::string resultat;
    int n = 0;
    for (const std::string& s : liste) {
      if (max > 0 && n >= max) break;
      if (s.empty() || s.find('\n') != std::string::npos) continue;
      if (n > 0) resultat.push_back('\n');
      resultat.append(s);
      n++;
    }
    char* sortie = static_cast<char*>(std::malloc(resultat.size() + 1));
    if (sortie == nullptr) return nullptr;
    std::memcpy(sortie, resultat.c_str(), resultat.size() + 1);
    return sortie;
  } catch (...) {
    return nullptr;
  }
}

KAP_EXPORT void kap_hunspell_liberer(char* p) { std::free(p); }

// Ajoute un mot au dictionnaire en mémoire (pas d'écriture sur disque).
// Si `exemple` n'est pas NULL, le mot reçoit les mêmes règles de flexion
// (pluriel, féminin...) que ce mot déjà connu.
KAP_EXPORT int kap_hunspell_ajouter(void* h, const char* mot,
                                    const char* exemple) {
  try {
    if (h == nullptr || mot == nullptr) return 0;
    Hunspell* hs = static_cast<Hunspell*>(h);
    if (exemple != nullptr && exemple[0] != '\0') {
      return hs->add_with_affix(std::string(mot), std::string(exemple));
    }
    return hs->add(std::string(mot));
  } catch (...) {
    return 0;
  }
}
