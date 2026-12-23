-- Như PDA gửi
EXEC GetKittingListDetailsNew NULL, NULL, '', '', 'PNYM1113ZB/AS', NULL, NULL, NULL, NULL, 0,
     '', '', '', '', '2026-12-24', '0', NULL, 1, '', 0, 1, 200, NULL;

-- Không giới hạn
EXEC GetKittingListDetailsNew NULL, NULL, '', '', 'PNYM1113ZB/AS', NULL, NULL, NULL, NULL, 0,
     '', '', '', '', '2026-12-24', '0', NULL, 1, '', 0, 1, 99999, NULL;

     SELECT COUNT(*) AS SoRC, COUNT(DISTINCT rc.Material) AS SoMa
FROM tblReceivingCard rc
JOIN tblBlockReceivingCard bl ON bl.ReceivingCardID = rc.ReceivingCardID AND bl.Status = 0
JOIN tblBlock b ON b.BlockID = bl.BlockID
WHERE b.Name = '2.P09G.1.09' AND rc.Status = 0 AND rc.CurrentQuantity <> 0;
