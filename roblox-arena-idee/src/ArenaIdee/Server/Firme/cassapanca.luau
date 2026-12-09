-- CASSAPANCA (stella J, trap): la cassapanca-trappola che si chiude di scatto resta. In piu' accanto al
-- nemico spunta la vecchia cassapanca del corredo: il coperchio si spalanca ("IL CORREDO DELLA NONNA!")
-- e ne volano fuori tre coperte ripiegate, che gli atterrano addosso una sopra l'altra, "PLOF! PLOF! PLOF!",
-- impacchettandolo tutto (rallentato). Poi la cassapanca chiude il coperchio, prende la rincorsa e salta
-- a sedersi sopra la pila: "SEDUTO!". Si scrolla la polvere e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(85, 50, 30)
	local IRON = Color3.fromRGB(60, 60, 65)
	local QUILTS = { Color3.fromRGB(230, 120, 140), Color3.fromRGB(120, 180, 230), Color3.fromRGB(240, 210, 110) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cI = item.colors[2] or IRON
			local c = G.fxColor(item.fx, QUILTS[1])
			local L = 3.8
			local box = S.part({ size = Vector3.new(3.8, 2, 2.2), color = cW, mat = "Wood", life = L })
			local lid = S.part({ size = Vector3.new(3.9, 0.5, 2.3), color = cW, mat = "Wood", life = L })
			local band1 = S.part({ size = Vector3.new(0.3, 2.05, 2.25), color = cI, mat = "Metal", life = L })
			local band2 = S.part({ size = Vector3.new(0.3, 2.05, 2.25), color = cI, mat = "Metal", life = L })
			local lock = S.part({ size = Vector3.new(0.5, 0.6, 0.2), color = cI, mat = "Metal", life = L })
			local st = { pos = nil, face = dir, y = -3, lidA = 0, squash = 1 }
			S.loop(function()
				if not box.Parent then
					return false
				end
				if not st.pos then
					return true
				end
				local base = S.face(st.pos + UP * st.y, st.face)
				local b = base * CFrame.new(0, 1 * st.squash, 0)
				box.Size = Vector3.new(3.8, 2 * st.squash, 2.2)
				box.CFrame = b
				band1.CFrame = b * CFrame.new(-1.2, 0, 0)
				band2.CFrame = b * CFrame.new(1.2, 0, 0)
				lock.CFrame = b * CFrame.new(0, 0.5, -1.15)
				lid.CFrame = base * CFrame.new(0, 2 * st.squash + 0.25, 1.1) * CFrame.Angles(st.lidA, 0, 0) * CFrame.new(0, 0, -1.15)
				return true
			end, L)
			local P, C
			local quilts = {}
			local function throwQuilt(i)
				if not (P and S.alive(rec) and box.Parent) then
					return
				end
				local q = S.part({ size = Vector3.new(3, 0.5, 2.4), color = item.colors[3] and i == 3 and item.colors[3] or QUILTS[i], mat = "Fabric", life = L - 0.3 * i })
				quilts[i] = q
				S.fly(q, C + UP * 2.5, P + UP * (2.4 + i * 0.55), 0.45, 4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * (5 + i * 0.5), { tx = "PLOF!", c = QUILTS[i], size = 0.8 })
					S.hit(u, P, 3, 2 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
				end)
			end
			S.seq({
				{ 0.15, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					local side = Vector3.new(-d.Z, 0, d.X)
					C = S.ground(P + side * 5)
					st.face = -side
					st.pos = C
					S.anim(0.3, function(a)
						st.y = -3 * (1 - S.ease.back(a))
					end)
					S.warn(P, 3, 1.5, c)
				end },
				{ 0.45, function()
					if not C then
						return
					end
					S.say(C + UP * 5, "IL CORREDO DELLA NONNA!", c, 0.9)
					S.anim(0.25, function(a)
						st.lidA = 1.9 * S.ease.back(a)
					end)
				end },
				{ 0.75, function() throwQuilt(1) end },
				{ 1.0, function() throwQuilt(2) end },
				{ 1.25, function() throwQuilt(3) end },
				{ 1.75, function()
					if not (P and S.alive(rec)) then
						return
					end
					S.anim(0.2, function(a)
						st.lidA = 1.9 * (1 - a)
					end)
					S.warn(P, 3.5, 0.85, cW)
					S.anim(0.35, function(a)
						st.squash = 1 - 0.3 * math.sin(a * math.pi)
					end)
				end },
				-- salta a sedersi sopra la pila
				{ 2.0, function()
					if not (P and S.alive(rec)) then
						return
					end
					local A = st.pos
					local top = P + UP * 4
					S.anim(0.55, function(a)
						st.pos = A:Lerp(top, a) + UP * (6 * 4 * a * (1 - a))
					end)
				end },
				{ 2.6, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8, { tx = "SEDUTO!", c = cW, size = 1.3 })
					S.shake(P, 0.6)
					S.fx("poof", { c = Color3.fromRGB(200, 190, 170), pos = P + UP * 2, r = 3.5 })
					S.hit(u, P, 3.5, 9 * k, { knock = 8, stun = 1, fx = item.fx, bag = rec })
					S.anim(0.25, function(a)
						st.squash = 1 - 0.35 * math.sin(a * math.pi)
					end)
				end },
				{ 3.1, function()
					S.fade(box, 0.4)
					S.fade(lid, 0.4)
					S.fade(band1, 0.4)
					S.fade(band2, 0.4)
					S.fade(lock, 0.4)
					for i = 1, 3 do
						if quilts[i] then
							S.fade(quilts[i], 0.4)
						end
					end
				end },
			})
		end,
	}
end
