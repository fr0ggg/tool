-- CONDIZIONATORE (stella J, aura): l'aria gelida attorno a te resta. In piu' sopra di te compare lo
-- split bianco: l'aletta si apre, "16 GRADI!", e soffia un getto azzurro dritto sul nemico (cerchio
-- d'avviso). "BRRR!": gli prende il COLPO D'ARIA, al collo gli spunta una sciarpona di lana e trema.
-- Poi "BIP! MODALITA' SWING!": l'aletta oscilla di qua e di la' e per terra si accende un arco di brina
-- (l'avviso); la lama d'aria gelida lo spazza come un tergicristallo, alza cristalli e congela chi prende.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 248, 250)
	local ICE = Color3.fromRGB(140, 210, 255)
	local WOOL = Color3.fromRGB(220, 60, 70)

	local function draught(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local c = G.fxColor(item.fx, item.colors[2] or ICE)
		local box = S.part({ size = Vector3.new(5, 1.6, 1.6), color = cW, life = 3.4 })
		local flap = S.part({ size = Vector3.new(4.6, 0.12, 0.8), color = cW, life = 3.4 })
		local led = S.part({ size = Vector3.new(0.6, 0.25, 0.1), color = c, neon = true, life = 3.4 })
		local scarf = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2.2, 2.2), color = WOOL, mat = "Fabric", transp = 1, life = 3.4 })
		local tail = S.part({ size = Vector3.new(0.6, 1.6, 0.2), color = WOOL, mat = "Fabric", transp = 1, life = 3.4 })
		local st = { flap = 0, yaw = 0, scarf = false }
		S.loop(function(dt, t)
			if not (box.Parent and u.alive and u.root) or t > 3.3 then
				return false
			end
			local cf = u.root.CFrame * CFrame.new(0, 6.5, 1.5)
			box.CFrame = cf
			flap.CFrame = cf * CFrame.new(0, -0.8, -0.8) * CFrame.Angles(0, st.yaw, 0) * CFrame.Angles(-st.flap, 0, 0) * CFrame.new(0, 0, 0.4)
			led.CFrame = cf * CFrame.new(1.8, 0.3, -0.82)
			if st.scarf and e.alive then
				local neck = G.pos(e) + UP * 1.5
				scarf.CFrame = CFrame.new(neck) * CFrame.Angles(0, 0, math.pi / 2)
				tail.CFrame = CFrame.new(neck + Vector3.new(0.6, -0.9, -0.9)) * CFrame.Angles(0.2, 0, math.sin(t * 14) * 0.25)
			end
			return true
		end, 3.4)
		S.anim(0.4, function(a)
			st.flap = a * 1.1
		end)
		S.say(box, "16 GRADI!", c, 0.8)
		local P, P2, d, O, rad
		local ARC = 8
		local function arcPoint(o, dd, r, f)
			local ang = (f - 0.5) * 1.6
			local ca, sa = math.cos(ang), math.sin(ang)
			return o + Vector3.new(dd.X * ca - dd.Z * sa, 0, dd.X * sa + dd.Z * ca) * r
		end
		S.seq({
			{ 0.35, function()
				if not (u.alive and e.alive) then
					return
				end
				P = S.ground(G.pos(e))
				S.warn(P, 4.5, 0.65, c)
				S.fx("line", { c = c, from = box.Position, to = P + UP * 2, w = 1.2 })
				S.show("smoke", P + UP * 3, { c = c, n = 6 })
			end },
			{ 1.0, function()
				if not (u.alive and P) then
					return
				end
				S.fx("cone", { c = c, dir = G.flatDir(G.pos(u), P), from = box.Position, range = (P - box.Position).Magnitude })
				S.show("label", P + UP * 6, { tx = "BRRR!", c = c, size = 1 })
				S.hit(u, P, 4.5, 3 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = bag })
				if e.alive and (G.pos(e) - P).Magnitude < 7 then
					st.scarf = true
					scarf.Transparency = 0
					tail.Transparency = 0
					S.say(G.pos(e) + UP * 3, "COLPO D'ARIA!", WOOL, 0.8)
				end
			end },
			-- "BIP!" modalita' SWING: l'aletta oscilla e la lama di freddo spazza un arco
			{ 1.5, function()
				if not (u.alive and e.alive) then
					return
				end
				O = S.ground(box.Position)
				P2 = S.ground(G.pos(e))
				d = G.flatDir(O, P2)
				if d.Magnitude < 0.5 then
					d = S.dir(u, ps.aim)
				end
				rad = math.clamp((P2 - O).Magnitude, 6, 30)
				S.say(box, "BIP! MODALITA' SWING!", c, 0.9)
				for n = 0, ARC do
					local q = arcPoint(O, d, rad, n / ARC)
					S.part({ shape = "Ball", size = Vector3.new(0.9, 0.3, 0.9), color = c, neon = true, transp = 0.3, life = 1.4, cf = CFrame.new(q + UP * 0.1) })
				end
				S.warn(P2, 4, 0.7, c)
			end },
			{ 2.2, function()
				if not (u.alive and P2) then
					return
				end
				st.scarf = false
				S.fade(scarf, 0.4)
				S.fade(tail, 0.4)
				local seen, last = {}, arcPoint(O, d, rad, 0) + UP * 2
				local cry = 0
				S.anim(0.5, function(a)
					st.yaw = (a - 0.5) * 1.6
					local p = arcPoint(O, d, rad, a) + UP * 2
					S.sweep(u, last, p, 2.6, 6 * k, { knock = 10, freeze = 1, fx = item.fx, bag = bag }, seen)
					last = p
					local want = math.floor(a * 6)
					while cry < want do
						cry = cry + 1
						local q = arcPoint(O, d, rad, cry / 6)
						S.fx("line", { c = c, from = box.Position, to = q + UP * 2, w = 0.8 })
						S.part({ shape = "Wedge", size = Vector3.new(0.8, 2.2, 1), color = Color3.fromRGB(210, 240, 255), mat = "Ice", transp = 0.2, life = 1,
							cf = S.face(q + UP * 1.1, d) })
					end
				end, function()
					st.yaw = 0
					S.show("label", P2 + UP * 6, { tx = "SURGELATO A 16 GRADI!", c = c, size = 1.2 })
					S.show("sparkle", P2 + UP * 2, { c = c, n = 10 })
				end)
			end },
			{ 2.9, function()
				S.anim(0.3, function(a)
					st.flap = 1.1 * (1 - a)
				end)
				S.fade(box, 0.4)
				S.fade(flap, 0.4)
				S.fade(led, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			draught(ps, item)
		end,
	}
end
