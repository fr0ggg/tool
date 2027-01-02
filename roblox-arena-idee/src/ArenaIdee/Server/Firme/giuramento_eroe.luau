-- GIURAMENTO DELL'EROE (stella Q, buff): prometti di proteggere tutti e tu e i tuoi alleati vi curate piano
-- piano, come sempre. Ma "TUTTI" vuol dire tutti: tra i piedi del nemico spunta un PULCINO sperduto che pigola
-- "PIO! AIUTO!" (il cerchio e' l'avviso). Un guantone da eroe blu e bianco si tuffa in picchiata a salvarlo,
-- "CI PENSO IO!", lo raccoglie al volo... e con la stessa planata travolge il nemico: "...OPS, SCUSA!".
-- Poi riporta il pulcino al sicuro accanto a te: "MIO EROE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(50, 90, 210)
	local WHITE = Color3.fromRGB(245, 248, 255)
	local CHICK = Color3.fromRGB(255, 225, 70)
	local BEAK = Color3.fromRGB(255, 140, 40)

	local function oath(ps, item)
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
		local cB = item.colors[1] or BLUE
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		-- il pulcino: corpo, testa, becco
		local body = S.part({ shape = "Ball", size = Vector3.new(1, 0.9, 1.1), color = CHICK, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = CHICK, life = L })
		local beak = S.part({ size = Vector3.new(0.25, 0.2, 0.35), color = BEAK, life = L })
		-- il guantone: palmo, pollice, polsino
		local palm = S.part({ shape = "Ball", size = Vector3.new(2.6, 2, 2.6), color = cB, life = L })
		local thumb = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1.4), color = cB, life = L })
		local cuff = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.4, 2.4), color = cW, life = L })
		local st = { chick = P + side * 1.4 + UP * 0.45, glove = G.pos(u) + UP * 4, gdir = d, carry = false }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local g = st.glove
			local gd = st.gdir
			palm.CFrame = CFrame.lookAt(g, g + gd)
			thumb.CFrame = CFrame.new(g + Vector3.new(-gd.Z, 0, gd.X) * 1.2 + UP * 0.5)
			cuff.CFrame = CFrame.lookAt(g - gd * 1.5, g) * CFrame.Angles(0, math.pi / 2, 0)
			local pc = st.carry and (g + UP * 1.4) or (st.chick + UP * math.abs(math.sin(t * 9)) * 0.35)
			body.CFrame = CFrame.lookAt(pc, pc - d)
			head.CFrame = CFrame.new(pc + UP * 0.6 - d * 0.25)
			beak.CFrame = CFrame.lookAt(pc + UP * 0.55 - d * 0.65, pc + UP * 0.55 - d * 2)
			return true
		end, L)
		S.show("bubble", G.pos(u) + UP * 6, { tx = "PROMETTO DI PROTEGGERE TUTTI!", c = cB, dur = 1.1 })
		S.say(st.chick + UP * 2, "PIO! AIUTO!", CHICK, 0.9)
		S.warn(P, 4, 1.05, c)
		S.seq({
			-- il guantone sale in alto e prende la mira
			{ 0.1, function()
				local from = st.glove
				S.anim(0.5, function(a)
					st.glove = from:Lerp(G.pos(u) - d * 2 + UP * 11, S.ease.out(a))
					st.gdir = (d * (1 - a) - UP * a * 0.8 + d * 0.2).Unit
				end)
				S.say(G.pos(u) + UP * 7, "CI PENSO IO!", cW, 0.7)
			end },
			-- picchiata radente: raccoglie il pulcino e travolge il nemico
			{ 0.7, function()
				if not (u.alive and palm.Parent) then
					return
				end
				local A = st.glove
				local B = P + UP * 1.4
				local C = P + d * 7 + UP * 6
				S.anim(0.55, function(a)
					local p
					if a < 0.75 then
						local b = a / 0.75
						p = A:Lerp(B, b * b)
						st.gdir = (B - A).Unit
					else
						local b = (a - 0.75) / 0.25
						p = B:Lerp(C, S.ease.out(b))
						st.gdir = (C - B).Unit
						st.carry = true
					end
					st.glove = p
				end)
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SWOOSH!", c = cB, size = 1.2 })
				S.show("props", P + UP, { mode = "ball", c = cW, c2 = cB, n = 8, size = 0.4 })
				S.fx("thud", { pos = P, r = 3.5 })
				S.hit(u, P - d * 2, 5.5, 9 * k, { knock = 26, up = 14, fx = item.fx, bag = bag })
			end },
			{ 1.45, function()
				S.say(P + d * 7 + UP * 8, "...OPS, SCUSA!", cW, 0.6)
			end },
			-- riporta il pulcino al sicuro accanto a te
			{ 1.8, function()
				if not palm.Parent then
					return
				end
				local from = st.glove
				local to = (u.alive and G.pos(u) or P) + side * 2.5 + UP * 2
				S.anim(0.6, function(a)
					st.glove = from:Lerp(to, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 4
					st.gdir = -d
				end, function()
					st.carry = false
					st.chick = S.ground(to) + UP * 0.45
					S.say(body, "MIO EROE!", CHICK, 0.8)
					S.show("sparkle", st.chick, { c = CHICK, c2 = cB, n = 10, r = 2 })
				end)
			end },
			{ 3.0, function()
				for _, p in ipairs({ body, head, beak, palm, thumb, cuff }) do
					S.fade(p, 0.3)
				end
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
				oath(ps, item)
			end, "giuramento_eroe")
		end,
	}
end
