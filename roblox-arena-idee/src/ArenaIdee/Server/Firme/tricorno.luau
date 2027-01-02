-- TRICORNO (stella P, buff): tu e la ciurma picchiate piu' forte, come sempre. In piu' il TRICORNO del
-- capitano diventa gigante, vola sopra il nemico agitando la sua piuma, "ORDINE DEL CAPITANO!", e gli cala
-- addosso coprendolo tutto (il cerchio e' l'avviso): "TUM!". Poi gira su se stesso come una trottola,
-- sempre piu' veloce, "GIRA, CIURMA!", e alla fine si alza di scatto in un grande saluto da capitano
-- che lo sbalza in aria: "OMAGGI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 28, 35)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local PLUME = Color3.fromRGB(235, 70, 80)

	local function captain(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cK = item.colors[1] or BLACK
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local L = 3.6
		local ok, hat = pcall(S.model, item, { height = 3.2 })
		if not ok or not hat then
			hat = S.part({ shape = "Cylinder", size = Vector3.new(2, 6, 6), color = cK })
		end
		S.remove(hat, L)
		local plume = S.part({ size = Vector3.new(0.5, 3, 1.2), color = PLUME, life = L })
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7, 7), color = cG, transp = 0.4, life = L })
		local st = { pos = G.pos(u) + UP * 4, ang = 0, spd = 1.5, wob = 0, flip = 0 }
		S.loop(function(dt, t)
			if not plume.Parent then
				return false
			end
			st.ang = st.ang + dt * st.spd
			local cf = CFrame.new(st.pos) * CFrame.Angles(st.flip, st.ang, math.sin(t * 9) * 0.12 * st.wob)
			if hat.Parent then
				S.place(hat, cf)
			end
			brim.CFrame = cf * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			plume.CFrame = cf * CFrame.new(1.6, 3.4, 0) * CFrame.Angles(0, 0, -0.5 + math.sin(t * 7) * 0.35)
			return u.alive
		end, L)
		S.say(st.pos + UP * 4, "ORDINE DEL CAPITANO!", cG, 0.8)
		local from = st.pos
		S.anim(0.45, function(a)
			st.pos = from:Lerp(P + UP * 9, S.ease.out(a)) + UP * math.sin(a * math.pi) * 3
		end)
		S.warn(P, 4, 1.1, c)
		S.seq({
			{ 0.9, function()
				S.anim(0.2, function(a)
					st.pos = (P + UP * 9):Lerp(P, a * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TUM!", c = cG, size = 1.2 })
					S.fx("thud", { pos = P, r = 3.5 })
					S.hit(u, P, 4, 5 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.2, function()
				st.wob = 1
				S.say(P + UP * 6, "GIRA, CIURMA!", PLUME, 0.8)
				S.anim(1, function(a)
					st.spd = 1.5 + 30 * a * a
				end)
				S.show("sparkle", P + UP, { c = cG, n = 10 })
				S.warn(P, 4.5, 0.85, c)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				st.wob = 0
				S.anim(0.5, function(a)
					st.pos = P + UP * 10 * S.ease.out(a)
					st.flip = -1.2 * math.sin(a * math.pi)
					st.spd = 31 * (1 - a)
				end)
				S.show("label", P + UP * 8, { tx = "OMAGGI!", c = cG, size = 1.3 })
				S.show("confetti", P + UP * 6, { c = cG, c2 = PLUME, n = 14 })
				S.hit(u, P, 4.5, 9 * k, { knock = 10, up = 30, fx = item.fx, bag = bag })
			end },
			{ 2.8, function()
				S.show("smoke", st.pos, { c = cK, n = 4 })
				if hat.Parent then
					S.fade(hat, 0.5)
				end
				S.fade(brim, 0.5)
				S.fade(plume, 0.6)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				captain(ps, item)
			end, "tricorno")
		end,
	}
end
