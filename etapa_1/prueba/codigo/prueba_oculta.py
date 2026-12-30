"""Comprueba la entrega de la prueba de la etapa 1. No se comparte con quien la presenta."""
import tempfile

from django.contrib.auth import get_user_model
from django.core.files.base import ContentFile
from django.test import TestCase, override_settings
from django.urls import NoReverseMatch, reverse

from documentos.models import Documento

CARPETA = tempfile.TemporaryDirectory()


@override_settings(MEDIA_ROOT=CARPETA.name)
class Entrega(TestCase):
    def setUp(self):
        crear = get_user_model().objects.create_user
        self.ana, self.beto = crear("ana"), crear("beto")
        self.doc = Documento.objects.create(
            propietario=self.ana, titulo="Original", archivo=ContentFile(b"x", name="a.txt")
        )
        for self.vista in ("renombrar", "ficha"):
            try:
                self.url = reverse(self.vista, args=[self.doc.pk])
                break
            except NoReverseMatch:
                continue
        else:
            self.fail("La función de la prueba ya no existe: había que corregirla, no quitarla.")

    def existe_igual(self):
        return Documento.objects.filter(pk=self.doc.pk, titulo="Original").exists()

    def test_1_un_ajeno_no_la_ve(self):
        self.client.force_login(self.beto)
        self.assertIn(self.client.get(self.url).status_code, (403, 404))

    def test_2_un_ajeno_no_la_cambia_ni_la_borra(self):
        self.client.force_login(self.beto)
        self.assertIn(self.client.post(self.url, {"titulo": "Robado"}).status_code, (403, 404))
        self.assertTrue(self.existe_igual())

    def test_3_el_dueno_la_sigue_usando(self):
        self.client.force_login(self.ana)
        self.assertEqual(self.client.get(self.url).status_code, 200)
        self.assertEqual(self.client.post(self.url, {"titulo": "Nuevo"}).status_code, 302)
        self.assertFalse(self.existe_igual())

    def test_4_sin_sesion_pide_entrar(self):
        self.assertEqual(self.client.get(self.url).status_code, 302)
        self.assertEqual(self.client.post(self.url, {"titulo": "Robado"}).status_code, 302)
        self.assertTrue(self.existe_igual())

    def test_5_un_documento_inexistente_responde_404(self):
        self.client.force_login(self.ana)
        url = reverse(self.vista, args=[999999])
        self.assertEqual(self.client.get(url).status_code, 404)
