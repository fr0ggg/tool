-- CASSONETTO (stella H, lancio): il cassonetto vola e atterra davanti al nemico ("SBAAANG!"). Il coperchio
-- si spalanca: "DIFFERENZIATA!". Escono tre sacchi colorati, ognuno sul suo cerchio d'avviso: il giallo di
-- plastica rimbalza e fa saltare ("BOING!"), quello blu di carta si sparpaglia e rallenta ("FRUSC!"), il
-- verde di vetro si frantuma ("CRASH!"). Per finire il coperchio sbatte e sbuffa una nuvola di puzza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(45, 95, 55)
	local STINK = Color3.fromRGB(150, 190, 60)
	local BAGS = {
		{ c = Color3.fromRGB(250, 210, 40), tx = "BOING!", t = 1.6 },
		{ c = Color3.fromRGB(60, 120, 230), tx = "FRUSC!", t = 1.85 },
		{ c = Color3.fromRGB(70, 180, 90), tx = "CRASH!", t = 2.1 },
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life, rec.expires = 4, G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, STINK)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local H = 4 * sz
			local B, d, side, bin, lid, T
			local function ok()
				return S.alive(rec) and u.alive and B ~= nil
			end
			-- un sacco vola dal cassonetto al suo cerchio e fa il suo effetto
			local function sacco(i, to)
				local b = BAGS[i]
				local sack = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.4, 1.6) * sz, color = b.c, mat = "Fabric", life = 1.5 })
				S.warn(to, 3, b.t - 1.0, b.c)
				S.fly(sack, B + UP * H, to + UP * 0.7, b.t - 1.05, 7, nil, 1)
				G.after(b.t - 1.0, function()
					if not ok() then
						return
					end
					S.remove(sack)
					S.show("label", to + UP * 4, { tx = b.tx, c = b.c, size = 0.9 })
					if i == 1 then
						S.fx("pop", { c = b.c, pos = to, r = 3 })
						S.hit(u, to, 3, 4 * k, { knock = 10, up = 28, fx = item.fx, bag = rec })
					elseif i == 2 then
						S.show("props", to, { c = b.c, n = 8, mode = "cube" })
						S.hit(u, to, 3, 3 * k, { knock = 5, slow = 1.5, fx = item.fx, bag = rec })
					else
						S.show("sparkle", to, { c = b.c, n = 12 })
						S.hit(u, to, 3, 5 * k, { knock = 30, fx = item.fx, bag = rec })
					end
				end, "cassonetto")
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 50)
					T = e and G.pos(e) or (G.pos(u) + dir * 18)
					d = G.flatDir(G.pos(u), T)
					side = Vector3.new(-d.Z, 0, d.X)
					B = S.ground(T - d * 5)
					S.warn(B, 3.5, 0.6, GREEN)
					bin = S.model(item, { height = H })
					S.remove(bin, 3.6)
					S.fly(bin, G.pos(u) + UP * 4, B, 0.6, 8, nil, 1)
				end },
				{ 0.8, function()
					if not (ok() and bin.Parent) then
						return
					end
					S.place(bin, S.face(B, d))
					S.show("label", B + UP * (H + 1), { tx = "SBAAANG!", c = item.colors[1] or GREEN, size = 1 })
					S.fx("thud", { pos = B, r = 3 })
					S.hit(u, B, 3.5, 5 * k, { knock = 25, fx = item.fx, bag = rec })
					lid = S.lid(bin, { size = Vector3.new(3.2 * sz, 0.3, 2.4 * sz), pos = Vector3.new(0, H + 0.1, 0),
						hinge = Vector3.new(0, 0, 1.2 * sz), color = item.colors[1] or GREEN })
				end },
				{ 1.0, function()
					if not ok() then
						return
					end
					if lid then
						lid:open(0.25, 120)
					end
					S.say(B + UP * (H + 3), "DIFFERENZIATA!", c, 0.9)
					local e = S.enemy(u, 50)
					local P = S.ground(e and G.pos(e) or T)
					sacco(1, P)
					sacco(2, P + side * 3.5)
					sacco(3, P - side * 3.5)
				end },
				{ 1.8, function()
					if ok() then
						S.warn(B, 7, 0.7, c)
					end
				end },
				{ 2.5, function()
					if not ok() then
						return
					end
					if lid then
						lid:close(0.12)
					end
					S.say(B + UP * (H + 3), "PUZZA!", c, 0.7)
					S.fx("cloud", { c = c, pos = B + UP, r = 7, time = 1.2 })
					S.show("smoke", B, { c = c, n = 8 })
					S.hit(u, B, 7, 4 * k, { knock = 15, fx = item.fx, bag = rec })
				end },
				{ 3.2, function()
					if bin and bin.Parent then
						S.fade(bin, 0.3)
					end
				end },
			})
		end,
	}
end
