import 'dart:io';

import 'package:blog_app/features/blog/domain/entities/blog.dart';
import 'package:blog_app/features/blog/domain/usecases/get_all_blogs.dart';
import 'package:blog_app/features/blog/domain/usecases/upload_blog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

part 'blog_event.dart';
part 'blog_state.dart';

class BlogBloc extends Bloc<BlogEvent, BlogState> {
  final UploadBlog _uploadBlog;
  final GetAllBlogs _getAllBlogs;

  BlogBloc({required UploadBlog uploadBlog, required GetAllBlogs getAllBlogs})
    : _uploadBlog = uploadBlog,
      _getAllBlogs = getAllBlogs,
      super(BlogInitial()) {
    on<BlogEvent>((event, emit) {
      emit(BlogLoading());
    });
    on<BlogUpload>(_onBlogUpload);
    on<BlogFetchAllBlogs>(_onFetchAllBlogs);
  }

  void _onBlogUpload(BlogUpload event, Emitter<BlogState> emit) async {
    final response = await _uploadBlog(
      UploadBlogParams(
        posterId: event.posterId,
        title: event.title,
        content: event.content,
        image: event.image,
        topics: event.topics,
      ),
    );

    response.fold(
      (failure) {
        print('BLOG UPLOAD FAILED: ${failure.message}');
        emit(BlogFailure(error: failure.message));
      },
      (blog) {
        print('BLOG UPLOAD SUCCEEDED --> ${blog.id}');
        emit(BlogUploadSuccess());
      },
    );
  }

  void _onFetchAllBlogs(
    BlogFetchAllBlogs event,
    Emitter<BlogState> emit,
  ) async {
    final response = await _getAllBlogs(NoParams());

    response.fold(
      (failure) {
        print('GET ALL BLOGS FETCH FAILED: ${failure.message}');
        emit(BlogFailure(error: failure.message));
      },
      (blog) {
        print('GET ALL BLOGS FETCH SUCCEEDED --> ${blog.length}');
        emit(BlogsDisplaySuccess(blog));
      },
    );
  }
}
