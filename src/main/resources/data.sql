--Insert 40 seats
--INSERT INTO seats (seat_number) VALUES
--('1A'), ('1B'), ('1C'), ('1D'),
--('2A'), ('2B'), ('2C'), ('2D'),
--('3A'), ('3B'), ('3C'), ('3D'),
--('4A'), ('4B'), ('4C'), ('4D'),
--('5A'), ('5B'), ('5C'), ('5D'),
--('6A'), ('6B'), ('6C'), ('6D'),
--('7A'), ('7B'), ('7C'), ('7D'),
--('8A'), ('8B'), ('8C'), ('8D'),
--('9A'), ('9B'), ('9C'), ('9D'),
--('10A'), ('10B'), ('10C'), ('10D');

INSERT INTO seats (seat_number) VALUES
('1A'), ('1B'), ('1C'), ('1D');

-- Insert routes with prices
INSERT INTO routes (from_location, to_location, price) VALUES
('A', 'B', 50.00),
('A', 'C', 100.00),
('A', 'D', 150.00),
('B', 'C', 50.00),
('B', 'D', 100.00),
('C', 'D', 50.00),
('B', 'A', 50.00),
('C', 'A', 100.00),
('D', 'A', 150.00),
('C', 'B', 50.00),
('D', 'B', 100.00),
('D', 'C', 50.00);