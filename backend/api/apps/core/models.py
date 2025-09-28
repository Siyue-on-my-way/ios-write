import uuid
from django.db import models


class TimeStampedModel(models.Model):
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    deleted_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        abstract = True


class Book(TimeStampedModel):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    client_id = models.UUIDField(default=uuid.uuid4, editable=False)
    name = models.CharField(max_length=255)

    def __str__(self) -> str:
        return self.name


class Volume(TimeStampedModel):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    client_id = models.UUIDField(default=uuid.uuid4, editable=False)
    book = models.ForeignKey(Book, on_delete=models.CASCADE, related_name="volumes")
    name = models.CharField(max_length=255)
    sort_index = models.IntegerField(default=0)

    def __str__(self) -> str:
        return f"{self.name} ({self.book.name})"


class Article(TimeStampedModel):
    TYPE_TXT = "txt"
    TYPE_MARKDOWN = "markdown"
    TYPE_CHOICES = (
        (TYPE_TXT, "Text"),
        (TYPE_MARKDOWN, "Markdown"),
    )

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    client_id = models.UUIDField(default=uuid.uuid4, editable=False)
    book = models.ForeignKey(Book, on_delete=models.CASCADE, related_name="articles")
    volume = models.ForeignKey(Volume, on_delete=models.CASCADE, related_name="articles")
    title = models.CharField(max_length=255)
    type = models.CharField(max_length=16, choices=TYPE_CHOICES, default=TYPE_TXT)
    content_raw = models.TextField(blank=True, default="")
    content_html = models.TextField(blank=True, default="")
    word_count = models.IntegerField(default=0)
    sort_index = models.IntegerField(default=0)

    class Meta:
        indexes = [
            models.Index(fields=["updated_at"]),
            models.Index(fields=["title"]),
        ]

    def __str__(self) -> str:
        return self.title


