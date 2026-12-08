-- AMBULANZA (stella B): l'ambulanza frena accanto a te con la sirena "NINO NINO!": le luci sul tetto
-- lampeggiano e un anello verde con le croci cura te e gli alleati vicini. Poi le porte dietro si
-- spalancano e la barella parte come un siluro sulla corsia segnata: investe i nemici, frena, torna
-- indietro e li prende di nuovo. Ogni nemico investito ti cura un po' (come la voce).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 50, 50)
	local AMBER = Color3.fromRGB(255, 170, 40)
	local GREEN = Color3.fromRGB(90, 255, 140)
	local WHITE = Color3.fromRGB(245, 245, 250)

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function sizeOf(model, h)
		local ok, _, size = pcall(function()
			return model:GetBoundingBox()
		end)
		if ok and typeof(size) == "Vector3" then
			return math.clamp(math.max(size.X, size.Z), h, h * 4), math.clamp(math.min(size.X, size.Z), h * 0.5, h * 2)
		end
		return h * 2.2, h
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		local amb = S.model(item, { height = math.clamp(item.height * (item.size or 1) * 0.8, 3, 7) })
		rec.model = amb
		local h = math.clamp(S.height(amb), 2.5, 8)
		local L, W = sizeOf(amb, h)
		-- il retro (porte) guarda verso il nemico: il muso verso di te
		local P0 = S.ground(spot + dir * 2)
		local face = S.face(P0, -dir)
		local extra = {}
		rec.extra = extra

		-- arriva in retromarcia frenando
		local from = P0 + dir * 16
		S.anim(0.6, function(a)
			if amb.Parent then
				S.place(amb, face + (S.ground(from:Lerp(P0, S.ease.out(a))) - face.Position))
			end
		end)

		-- luci della sirena sul tetto (lampeggiano a turno)
		local lights = {}
		for i = 1, 2 do
			lights[i] = S.part({ size = Vector3.new(W * 0.25, h * 0.12, h * 0.2), color = (i == 1) and RED or AMBER, neon = true, life = 7 })
			extra[#extra + 1] = lights[i]
		end
		local st = { siren = false }
		S.loop(function(dt, t)
			if not okm(rec, amb) then
				return false
			end
			local cf = S.cf(amb)
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				lights[i].CFrame = cf * CFrame.new(sx * W * 0.2, h + h * 0.05, -L * 0.1)
				local on = st.siren and (math.floor(t * 6) % 2 == i - 1)
				lights[i].Transparency = on and 0 or 0.6
			end
			return true
		end, 7)

		-- porte dietro (due ante sul cardine laterale)
		local dw = W * 0.45
		local doors = {}
		for i = 1, 2 do
			local sx = (i == 1) and -1 or 1
			doors[i] = S.lid(amb, {
				size = Vector3.new(dw, h * 0.7, 0.25),
				pos = Vector3.new(sx * dw * 0.5, h * 0.45, L * 0.5 + 0.15),
				hinge = Vector3.new(sx * dw * 0.5, 0, 0),
				axis = "y",
				color = WHITE,
			})
			extra[#extra + 1] = doors[i].part
		end

		S.seq({
			-- 1) sirena e cura
			{ 0.6, function()
				if not okm(rec, amb) then
					return
				end
				st.siren = true
				S.say(amb, "NINO NINO!", RED, 1.4)
				local p = S.ground(S.cf(amb).Position)
				S.show("ring", p + UP, { c = GREEN, r = 14, n = 2 })
				S.show("glyphs", p + UP * 2, { tx = "+", c = GREEN, mode = "rise", dur = 1.2 })
				for _, a in ipairs(G.allies(u.team, p, 14)) do
					G.heal(a.u, 14 * k, u)
				end
			end },
			-- 2) le porte si spalancano, corsia della barella (avviso)
			{ 1.5, function()
				if not okm(rec, amb) then
					return
				end
				doors[1]:open(0.35, -110)
				doors[2]:open(0.35, 110)
				S.say(amb, "LARGO! URGENZA!", AMBER, 1)
			end },
			{ 1.7, function()
				if not okm(rec, amb) then
					return
				end
				local back = S.cf(amb).Position + dir * (L * 0.5 + 1)
				local e = S.enemy(u, 45)
				local goal = e and G.pos(e) or (back + dir * 20)
				local rd = G.flatDir(back, goal)
				if rd.Magnitude < 0.1 then
					rd = dir
				end
				local far = S.ground(back + rd * math.clamp((Vector3.new(goal.X, back.Y, goal.Z) - back).Magnitude + 8, 14, 30))
				local A = S.ground(back)
				S.fx("line", { from = A + UP * 0.25, to = far + UP * 0.25, c = WHITE, w = 3 })
				S.warn(S.ground((A + far) / 2), 3.5, 0.7, RED)
				-- la barella: lettino bianco su ruotine
				local bed = S.part({ size = Vector3.new(1.8, 0.35, 4), color = WHITE, life = 5 })
				local frame = S.part({ size = Vector3.new(1.5, 0.9, 3.4), color = Color3.fromRGB(150, 150, 160), mat = "Metal", transp = 0.4, life = 5 })
				local pillow = S.part({ size = Vector3.new(1.4, 0.3, 0.8), color = Color3.fromRGB(150, 210, 255), life = 5 })
				extra[#extra + 1] = bed
				extra[#extra + 1] = frame
				extra[#extra + 1] = pillow
				local function put(p, d)
					local cf = S.face(p, d)
					bed.CFrame = cf * CFrame.new(0, 1.3, 0)
					frame.CFrame = cf * CFrame.new(0, 0.55, 0)
					pillow.CFrame = cf * CFrame.new(0, 1.6, 1.4)
				end
				put(A, rd)
				local healed = {}
				local function onHits(hits)
					for i = 1, #hits do
						S.show("label", hits[i], { tx = "RICOVERATO!", c = GREEN })
						if not healed[hits[i]] then
							healed[hits[i]] = true
							G.heal(u, 6 * k, u)
						end
					end
				end
				S.seq({
					-- 3) parte come un siluro
					{ 0.7, function()
						if not S.alive(rec) then
							return
						end
						S.say(A + UP * 3, "BARELLA IN ARRIVO!", WHITE, 0.8)
						local seen = {}
						local last = A
						S.anim(0.45, function(a)
							if not bed.Parent then
								return
							end
							local p = A:Lerp(far, S.ease.out(a))
							put(p, rd)
							onHits(S.sweep(u, last + UP * 1.5, p + UP * 1.5, 2.2, 9 * k, { knock = 50, fx = item.fx, bag = rec }, seen))
							last = p
						end, function()
							if not S.alive(rec) then
								return
							end
							-- frena, avviso del ritorno, torna indietro
							S.say(far + UP * 3, "SKRIIK!", Color3.new(1, 1, 1), 0.6)
							S.warn(S.ground((A + far) / 2), 3.5, 0.6, RED)
							S.seq({
								{ 0.6, function()
									if not S.alive(rec) then
										return
									end
									local seen2 = {}
									local last2 = far
									S.anim(0.45, function(a)
										if not bed.Parent then
											return
										end
										local p = far:Lerp(A, S.ease.inOut(a))
										put(p, rd)
										onHits(S.sweep(u, last2 + UP * 1.5, p + UP * 1.5, 2.2, 6 * k, { knock = 40, fx = item.fx, bag = rec }, seen2))
										last2 = p
									end, function()
										S.remove(bed)
										S.remove(frame)
										S.remove(pillow)
										if okm(rec, amb) then
											doors[1]:close(0.25)
											doors[2]:close(0.25)
											S.say(amb, "PAZIENTE A BORDO!", GREEN, 0.9)
										end
									end)
								end },
							})
						end)
					end },
				})
			end },
			-- 4) se ne va a sirena spiegata
			{ 4.6, function()
				if not okm(rec, amb) then
					return
				end
				local f0 = S.cf(amb)
				S.anim(0.8, function(a)
					if amb.Parent then
						S.place(amb, f0 - dir * (26 * a * a))
					end
				end, function()
					if amb.Parent then
						S.fade(amb, 0.3)
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6
			rec.expires = G.now() + 6
			run(rec, spot or S.front(u, 7), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			for _, p in ipairs(rec.extra or {}) do
				S.remove(p)
			end
		end,
	}
end
