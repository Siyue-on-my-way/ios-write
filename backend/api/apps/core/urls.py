from django.urls import include, path
from rest_framework.routers import DefaultRouter

from .views import (
    ArticleViewSet,
    BookViewSet,
    VolumeViewSet,
    backup_articles,
    snapshot_changes,
)


router = DefaultRouter()
router.register(r"books", BookViewSet, basename="book")
router.register(r"volumes", VolumeViewSet, basename="volume")
router.register(r"articles", ArticleViewSet, basename="article")


urlpatterns = [
    path("", include(router.urls)),
    path("backup/articles", backup_articles, name="backup-articles"),
    path("backup/snapshot", snapshot_changes, name="backup-snapshot"),
]


