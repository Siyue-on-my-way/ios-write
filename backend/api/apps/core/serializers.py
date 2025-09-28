from rest_framework import serializers

from .models import Article, Book, Volume


class BookSerializer(serializers.ModelSerializer):
    class Meta:
        model = Book
        fields = [
            "id",
            "client_id",
            "name",
            "created_at",
            "updated_at",
        ]


class VolumeSerializer(serializers.ModelSerializer):
    class Meta:
        model = Volume
        fields = [
            "id",
            "client_id",
            "book",
            "name",
            "sort_index",
            "created_at",
            "updated_at",
        ]


class ArticleSerializer(serializers.ModelSerializer):
    class Meta:
        model = Article
        fields = [
            "id",
            "client_id",
            "book",
            "volume",
            "title",
            "type",
            "content_raw",
            "content_html",
            "word_count",
            "sort_index",
            "created_at",
            "updated_at",
        ]


