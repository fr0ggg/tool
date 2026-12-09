-- INFLUENCER (stella E, evocazione): ti metti in posa col telefono in mano ("CIAO A TUTTI!") e i
-- follower arrivano di corsa attorno al nemico piu' vicino (cerchio rosa). Tutti alzano il telefono
-- e "FLASH!": un lampo accecante stordisce chi e' dentro. Poi gli girano attorno chiedendo "SELFIE?":
-- finche' resta nel cerchio di fan cammina piano. Alla fine piovono cuori e il contatore "+1000 LIKE".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 110, 190)
	local WHITE = Color3.new(1, 1, 1)
	local PHONE = Color3.fromRGB(30, 30, 40)

	local function show(rec)
		local u = S.owner(rec)
		if not (u and u.alive and u.root) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, (item.colors or {})[1] or PINK)
		local phone = S.part({ size = Vector3.new(0.9, 1.5, 0.15), color = PHONE, life = 4 })
		S.say(u.model, "CIAO A TUTTI!", c, 1)
		local center, tgt
		local fans, phones = {}, {}
		for _, me in ipairs(rec.units) do
			if me.alive and #fans < 6 then
				fans[#fans + 1] = me
				S.hold(me, 2.9)
				phones[#fans] = S.part({ size = Vector3.new(0.5, 0.9, 0.1), color = PHONE, life = 3 })
			end
		end
		S.loop(function(dt, t)
			if not (u.alive and u.root and S.alive(rec)) then
				S.remove(phone)
				return false
			end
			if phone.Parent then
				local look = u.root.CFrame.LookVector
				phone.CFrame = CFrame.lookAt(u.root.Position + look * 1.4 + UP * 1.6, u.root.Position + UP * 1.6)
			end
			if center then
				if tgt and tgt.alive and t < 2.5 then
					-- il cerchio di fan insegue piano il bersaglio: scappando si esce
					local tp = S.ground(G.pos(tgt))
					local d = tp - center
					if d.Magnitude > 0.1 then
						center = center + d.Unit * math.min(d.Magnitude, 7 * dt)
					end
				end
				for i = 1, #fans do
					local me = fans[i]
					if me.alive then
						local ang = i * math.pi * 2 / #fans + t * 1.2
						me.pos = S.ground(center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 4.5)
						me.facing = G.flatDir(me.pos, center)
						if phones[i] and phones[i].Parent then
							phones[i].CFrame = CFrame.lookAt(me.pos + UP * 4.5 + me.facing * 0.6, center + UP * 3)
						end
					end
				end
			end
			return t < 2.9
		end, 3.2)
		print("DBGINF start", G.now(), #fans)
		S.seq({
			-- i fan arrivano attorno al bersaglio (cerchio d'avviso)
			{ 0.3, function()
				tgt = u.alive and S.enemy(u, 45)
				center = S.ground(tgt and G.pos(tgt) or S.front(u, 12))
				S.warn(center, 5, 0.9, c)
				S.show("label", center + UP * 6, { tx = "SORRIDI!", c = c })
			end },
			-- il lampo
			{ 1.2, function()
				if not (u.alive and center and S.alive(rec)) then
					return
				end
				S.show("flash", center, { c = WHITE, r = 12 })
				S.flash(center + UP * 3, WHITE, 6)
				print("DBGINF flash", G.now(), tgt and (G.pos(tgt) - center).Magnitude); local _, list = S.hit(u, center, 5, 6 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1, 1, u)
					S.show("label", list[i].u, { tx = "FLASH!", c = WHITE })
				end
			end },
			{ 1.5, function()
				if fans[1] and fans[1].alive and fans[1].model then
					S.say(fans[1].model, "SELFIE?", c, 0.8)
				end
				if fans[4] and fans[4].alive and fans[4].model then
					S.say(fans[4].model, "UNA FOTO!", c, 0.8)
				end
			end },
		})
		-- chi resta nel cerchio di fan rallenta
		for n = 1, 3 do
			G.after(1.3 + n * 0.35, function()
				if not (u.alive and center and S.alive(rec)) then
					return
				end
				local list = S.targets(u.team, center, 4.5)
				for i = 1, #list do
					S.status(list[i].u, "slow", 0.6, 0.5, u)
				end
			end, "selfie")
		end
		-- gran finale: pioggia di cuori (avviso 0,6 s)
		G.after(2, function()
			if u.alive and center and S.alive(rec) then
				S.warn(center, 4.5, 0.6, PINK)
			end
		end, "cuori")
		G.after(2.6, function()
			if not (u.alive and center and S.alive(rec)) then
				return
			end
			S.show("glyphs", center + UP * 2, { tx = "<3", c = PINK, n = 12, mode = "burst" })
			S.show("label", center + UP * 7, { tx = "+1000 LIKE", c = PINK, size = 1.2 })
			local nn = S.hit(u, center, 4.5, 4 * k, { knock = 35, fx = item.fx, bag = rec }); print("DBGINF hearts", nn, tgt and tgt.alive, tgt and (G.pos(tgt) - center).Magnitude, G.now())
			S.remove(phone)
			for i = 1, #phones do
				S.remove(phones[i])
			end
		end, "cuori")
	end

	return {
		onSpawn = function(rec)
			show(rec)
		end,
	}
end
