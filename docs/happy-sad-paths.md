# MyShelf Happy and Sad Paths

-- 1. Create Account

- Happy Path
1. User opens the sign-up page.
2. User enters a valid username, email, and password.
3. User clicks Create Account.
4. The account is created successfully.
5. User is taken to their profile or home page.

- Sad Path
1. User opens the sign-up page.
2. User leaves a required field empty or enters an email already in use.
3. User clicks Create Account.
4. An error message is displayed.
5. The user remains on the sign-up page and can correct the information.


-- 2. Login

- Happy Path
1. User opens the login page.
2. User enters the correct email and password.
3. User clicks Login.
4. User is successfully logged in.
5. User is taken to their home page or profile.

- Sad Path
1. User opens the login page.
2. User enters an incorrect email or password.
3. User clicks Login.
4. An error message is displayed.
5. User remains on the login page.


-- 3. Search for Media

- Happy Path
1. User opens the Explore page.
2. User enters a movie, book, or show title.
3. Matching search results appear.
4. User selects the desired result.
5. The media information page opens.

- Sad Path
1. User opens the Explore page.
2. User enters a title that does not exist.
3. No matching results are found.
4. The website displays a "No results found" message.
5. User can try another search.


-- 4. Filter Media

- Happy Path
1. User opens the Explore page.
2. User chooses a filter such as Movies, Books, or TV Shows.
3. The page updates to show only that type of media.
4. User selects an item.

- Sad Path
1. User selects a filter.
2. No media matches the selected filter.
3. The website displays a message saying no results are available.
4. User can remove or change the filter.


-- 5. Add Media to Shelf

- Happy Path
1. User opens a media page.
2. User clicks Add to Shelf.
3. User chooses the shelf or category.
4. The media is added successfully.
5. The item appears on the user's profile shelf.

- Sad Path
1. User opens a media page.
2. User tries to add an item that is already on their shelf.
3. The website detects the duplicate.
4. The website informs the user that the item has already been added.


-- 6. Write a Review

- Happy Path
1. User opens a media item from their shelf.
2. User clicks Write Review.
3. User selects a rating out of 10.
4. User writes their review.
5. User clicks Submit.
6. The review is saved and displayed.

- Sad Path
1. User opens the review form.
2. User does not select a required rating.
3. User clicks Submit.
4. The website displays an error such as "Please select a rating."
5. User can correct the review and submit again.


-- 7. Edit a Review

- Happy Path
1. User opens one of their existing reviews.
2. User clicks Edit Review.
3. User changes the rating or review text.
4. User clicks Save.
5. The updated review is displayed.

- Sad Path
1. User edits a review.
2. User removes required information or enters invalid information.
3. User clicks Save.
4. The website displays an error.
5. The original review remains unchanged until valid changes are submitted.


-- 8. Remove Media From Shelf

- Happy Path
1. User opens an item on their shelf.
2. User clicks Remove from Shelf.
3. User confirms the removal.
4. The item is removed from their shelf.

- Sad Path
1. User clicks Remove from Shelf.
2. User cancels the confirmation.
3. The item remains on their shelf.


-- 9. View Profile Shelf

- Happy Path
1. User opens their profile.
2. Their bookshelf is displayed.
3. User selects an item from the shelf.
4. The item's rating, review, and information are displayed.

- Sad Path
1. User opens their profile but has not added any media yet.
2. The shelf is empty.
3. The website displays a message such as "Your shelf is empty."
4. The user is given an option to explore media.


-- 10. Log Out

- Happy Path
1. User clicks Log Out.
2. The user's session ends.
3. User is returned to the landing or login page.

- Sad Path
1. User attempts to access a protected page after logging out.
2. The website detects that the user is not logged in.
3. The user is redirected to the login page.
