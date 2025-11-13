/*
 PTSMessagingCell.h
 
Copyright (C) 2012 pontius software GmbH

This program is free software: you can redistribute and/or modify
it under the terms of the Createive Commons (CC BY-SA 3.0) license
*/

#import <UIKit/UIKit.h>
#import "BLMultiColorLoader.h"


/** \class PTSMessagingCell
    \brief This class extends a UITableViewCell with a style similar to that of the SMS-App (iOS). It displays a text-message of any size (only limited by the capabilities of UIView), a timestamp (if given) and an avatar-Image (if given). 
 
    The cell will properly respond to orientation-changes and can be displayed on iPhones and iPads. The usage of this class is very simple: Initialize it, using the initMessagingCellWithReuseIdentifier:(NSString*)reuseIdentifier-Method and afterwards set its properties, as you would with a commom UITabelViewCell.
 
    The class also implements behaviour regarding gesture recognizers and Copy/Paste. The PTSMessagingCells are selectable and its content can be copied to the clipboard.
 
    @author Ralph Gasser
    @date 2011-08-08
    @version 1.5
    @copyright Copyright 2012, pontius software GmbH
 */

@interface PTSMessagingCell : UITableViewCell {
    /*Subview of the MessaginCell, containing the Avatar-Image (if specified). It can be set in the cellForRowAtIndexPath:-Method.*/
    UIImageView* avatarImageView;
    
    /*Subview of the MessaginCell, containing the timestamp (if specified). It can be set in the cellForRowAtIndexPath:-Method.*/
    UILabel* timeLabel;
    
    /*Subview of the MessagingCell, containing the actual message. It can be set in the cellForRowAtIndexPath:-Method.*/
    UILabel* messageLabel;
    
    UILabel* messagetimeLabel;

    /*Specifies, if the message of the current cell was received or sent. This influences the way, the cell is rendered.*/
    BOOL sent;
    
    
    /*This is a private subview of the MessagingCell. It is not intended do be editable.*/
    @private UIView * messageView;
    
    /*This is a private subview of the MessagingCell, containing the ballon-graphic. It is not intended do be editable.*/
    @private UIImageView * balloonView;
    @private UIImageView * backgroundImage;
    
    UIImageView *ChatImageView;
}


@property (nonatomic, readonly) UIView * messageView;
@property (nonatomic, readonly) UIImageView * backgroundImage;
@property (nonatomic, readonly) UIImageView * avatarImageView;
@property (nonatomic, readonly) UIImageView * balloonView;
@property (nonatomic, readonly) UIImageView *ChatImageView;

@property (nonatomic, readonly) UILabel * messageLabel;
@property (nonatomic, readonly) UILabel * titleLabel;
@property (nonatomic, readonly) UILabel * priceLabel;
@property (nonatomic, readonly) UILabel * timeLabel;
@property (nonatomic, readonly) UIView * firstview;
@property (nonatomic, readonly) UIView * loadBG;
@property (nonatomic, readonly) UIView * secondview;
@property (nonatomic, readonly) UILabel *messagetimeLabel;
@property (nonatomic, readonly) BLMultiColorLoader *imageLoader;

@property (nonatomic, readonly) UIView * declineView;
@property (nonatomic, readonly) UIImageView * decline_proImage;
@property (nonatomic, readonly) UILabel *declineTitleLbl;
@property (nonatomic, readonly) UIImageView * declineImage;
@property (nonatomic, readonly) UILabel *declineTimeLbl;
@property (nonatomic, readonly) UILabel *declinePriceLbl;

@property (nonatomic, readonly) UIView * acceptView;
@property (nonatomic, readonly) UIImageView * accept_proImage;
@property (nonatomic, readonly) UILabel * acceptTitleLbl;
@property (nonatomic, readonly) UIImageView * acceptImage;
@property (nonatomic, readonly) UILabel * acceptTimeLbl;
@property (nonatomic, readonly) UILabel * acceptPriceLbl;
@property (nonatomic, readonly) UILabel * deletProLbl;
@property (nonatomic, readonly) UIImageView * deleteProImage;





@property (assign) BOOL sent;
@property (assign) BOOL showimage;
@property (assign) BOOL showTime;
@property (assign) float cellwindowWidth;
@property (nonatomic, readonly) UIView * buttonView;
@property (nonatomic,retain) UIButton * acceptBtn;
@property (nonatomic,retain) UIButton * offerBuyNowBtn;
@property (nonatomic,retain) UIButton * declineBtn;
@property (nonatomic,retain) NSString * type;
@property (nonatomic,retain) NSString * offerStatus;
@property (nonatomic) int offer_type;
@property (nonatomic) int buyNow_Status;
@property (nonatomic) int item_status;




/**Returns the text margin in horizontal direction.
 @return CGFloat containing the horizontal text margin.
 */
+(CGFloat)textMarginHorizontal;

/**Returns the text margin in vertical direction.
    @return CGFloat containing the vertical text margin.
*/
+(CGFloat)textMarginVertical;

/** Returns the maximum width for a single message. The size depends on the UIInterfaceIdeom (iPhone/iPad). FOR CUSTOMIZATION: To edit the maximum width, edit this method.
 @return CGFloat containing the maximal width.
 */
+(CGFloat)maxTextWidth;
+(CGFloat)maxTitleTextWidth;
+(CGFloat)maxTypeMsgTextWidth;

/** Calculates and returns the size of a frame containing the message, that is given as a parameter.
    @param message NSString containing the message string.
    @return CGSize containing the size of the message (w/h).
 */
+(CGSize)messageSize:(NSString*)message;
+(CGSize)tilteSize:(NSString*)message;
+(CGSize)typeMsgSize:(NSString*)message;

/**  Returns the ballon-Image for specified conditions.
    @param sent Indicates, wheather the message has been sent or received.
    @param selected Indicates, wheather the cell has been selected.
 FOR CUSTOMIZATION: To edit the image, user your own names in this method.
*/
+(UIImage*)balloonImage:(BOOL)sent isSelected:(BOOL)selected;

/**Initializes the PTSMessagingCell.
    @param reuseIdentifier NSString* containing a reuse Identifier.
    @return Instanze of the initialized PTSMessagingCell. 
*/
-(id)initMessagingCellWithReuseIdentifier:(NSString*)reuseIdentifier;

@end

