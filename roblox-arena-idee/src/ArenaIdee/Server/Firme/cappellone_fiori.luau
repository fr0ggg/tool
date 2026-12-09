-- CAPPELLONE (stella Q, summon): dai fiori del cappello escono le farfalle che confondono, come sempre. In piu'
-- il CAPPELLONE a tesa larga si stacca e vola sopra il nemico muovendo la tesa molle come una medusa, "FLAP...
-- FLAP...", con un grande fiore chiuso in cima (il cerchio e' l'avviso). "FLOP!": gli si cala addosso fino
-- alle spalle e lui non vede piu' niente. Poi il fiore in cima si gonfia e SBOCCIA di colpo, petali spalancati:
-- il cappello salta via e lo fa volare tra petali e coriandoli: "SBOCCIATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 190)
	local YELLOW = Color3.fromRGB(255, 220, 80)
	local STRAW = Color3.fromRGB(240, 225, 180)
	local SEG = 8
	local PET = 6

	return {
		onSpawn = function(rec)
			G.after(0.3, function()
				if not S.alive(rec) then
					return
				end
				local u = S.owner(rec)
				if not (u and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				if not e then
					return
				end
				local item = rec.item
				local k = S.mul(item)
				local cP = item.colors[1] or PINK
				local cY = item.colors[2] or YELLOW
				local c = G.fxColor(item.fx, cP)
				local P = S.ground(G.pos(e))
				local L = 3.8
				local brim = {}
				for i = 1, SEG do
					brim[i] = S.part({ size = Vector3.new(3.4, 0.3, 2.6), color = STRAW, mat = "Fabric", life = L })
				end
				local crown = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 5.2, 5.2), color = STRAW, mat = "Fabric", life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 5.4, 5.4), color = cP, life = L })
				local core = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cY, life = L })
				local pet = {}
				for i = 1, PET do
					pet[i] = S.part({ size = Vector3.new(1.1, 2.2, 0.3), color = cP, life = L })
				end
				-- pos: centro della tesa; flap: ampiezza della tesa molle; open: petali (0 chiusi, 1 aperti)
				local st = { pos = G.pos(u) + UP * 6, flap = 1, open = 0, swell = 1 }
				S.loop(function(dt, t)
					if not crown.Parent then
						return false
					end
					local base = CFrame.new(st.pos) * CFrame.Angles(0, t * 0.8, 0)
					local f = math.sin(t * 7) * 0.45 * st.flap
					for i = 1, SEG do
						local a = i * 2 * math.pi / SEG
						brim[i].CFrame = base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -2.4) * CFrame.Angles(f, 0, 0) * CFrame.new(0, 0, -1.2)
					end
					crown.CFrame = base * CFrame.new(0, 1.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
					band.CFrame = base * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
					local top = base * CFrame.new(0, 2.7, 0)
					core.CFrame = top * CFrame.new(0, 0.6, 0)
					core.Size = Vector3.new(1.4, 1.4, 1.4) * st.swell
					for i = 1, PET do
						pet[i].CFrame = top * CFrame.Angles(0, i * 2 * math.pi / PET, 0) * CFrame.Angles(-0.15 - 1.35 * st.open, 0, 0) * CFrame.new(0, 1.1 * st.swell, 0)
					end
					return S.alive(rec)
				end, L)
				S.say(crown, "FLAP... FLAP...", cY, 0.9)
				local from = st.pos
				S.anim(0.7, function(a)
					st.pos = from:Lerp(P + UP * 9, S.ease.inOut(a))
				end)
				S.warn(P, 4, 1.1, c)
				S.seq({
					{ 0.85, function()
						local p0 = st.pos
						S.anim(0.25, function(a)
							st.pos = p0:Lerp(P + UP * 3.2, a * a)
							st.flap = 1 - a
						end)
					end },
					{ 1.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "FLOP!", c = STRAW, size = 1.2 })
						S.hit(u, P, 4, 5 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
						S.status(e, "confuse", 1.5)
						S.warn(P, 4.6, 1, c)
						S.say(P + UP * 6, "?!", cP, 0.6)
						S.anim(0.9, function(a)
							st.swell = 1 + a * 0.8
						end)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.18, function(a)
							st.open = S.ease.back(a)
						end)
						S.show("label", P + UP * 10, { tx = "SBOCCIATO!", c = cP, size = 1.2 })
						S.show("confetti", P + UP * 6, { c = cP, c2 = cY, n = 16 })
						S.hit(u, P, 4.6, 8 * k, { knock = 10, up = 18, fx = item.fx, bag = rec })
						local p0 = st.pos
						S.anim(1, function(a)
							st.pos = p0 + UP * 10 * S.ease.out(a)
							st.flap = a
						end)
					end },
					{ 3, function()
						for i = 1, SEG do
							S.fade(brim[i], 0.6)
						end
						for i = 1, PET do
							S.fade(pet[i], 0.6)
						end
						S.fade(crown, 0.6)
						S.fade(band, 0.6)
						S.fade(core, 0.6)
					end },
				})
			end, "cappellone_fiori")
		end,
	}
end
