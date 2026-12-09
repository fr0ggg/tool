-- INFLUENCER (stella E, evocazione): ti metti in posa col telefono in mano ("CIAO A TUTTI! IN DIRETTA!") e i
-- follower si mettono in fila dietro di te, telefoni alzati, a guardare il nemico piu' vicino (cerchio rosa).
-- Poi "CHAT IMPAZZITA!": dai loro telefoni partono a raffica i fumetti dei commenti, "WOW", "LOL", "TOP!",
-- che volano ad arco e gli piovono addosso facendolo camminare piano. Alla fine piovono cuori e il
-- contatore "+1000 LIKE" lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 110, 190)
	local PHONE = Color3.fromRGB(30, 30, 40)
	local WORDS = { "WOW", "LOL", "TOP!", "<3", "SI'!", "DAI!" }
	local BUB = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 200, 230), Color3.fromRGB(200, 230, 255) }

	local function live(rec)
		local u = S.owner(rec)
		if not (u and u.alive and u.root) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, (item.colors or {})[1] or PINK)
		local phone = S.part({ size = Vector3.new(0.9, 1.5, 0.15), color = PHONE, life = 3.4 })
		S.say(u.model, "CIAO A TUTTI! IN DIRETTA!", c, 1)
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
			local back = G.pos(u)
			local look = u.root.CFrame.LookVector
			if center then
				look = G.flatDir(back, center)
				if look.Magnitude < 0.1 then
					look = u.root.CFrame.LookVector
				end
			end
			if phone.Parent then
				phone.CFrame = CFrame.lookAt(u.root.Position + look * 1.4 + UP * 1.6, u.root.Position + UP * 1.6)
			end
			if center then
				-- i fan in fila dietro di te, telefoni alzati verso il bersaglio
				local side = Vector3.new(-look.Z, 0, look.X)
				for i = 1, #fans do
					local me = fans[i]
					if me.alive then
						local x = (i - (#fans + 1) / 2) * 2.4
						me.pos = S.ground(back - look * 3.5 + side * x)
						me.facing = look
						if phones[i] and phones[i].Parent then
							phones[i].CFrame = CFrame.lookAt(me.pos + UP * (4.5 + math.sin(t * 8 + i) * 0.15) + look * 0.6, center + UP * 3)
						end
					end
				end
			end
			return t < 2.9
		end, 3.2)
		S.seq({
			{ 0.3, function()
				tgt = u.alive and S.enemy(u, 45)
				center = S.ground(tgt and G.pos(tgt) or S.front(u, 12))
				S.warn(center, 4, 0.9, c)
				S.show("label", center + UP * 6, { tx = "CHAT IMPAZZITA!", c = c, size = 1.1 })
			end },
		})
		-- la raffica di commenti: ogni fumetto vola ad arco da un telefono al bersaglio
		for n = 1, 12 do
			G.after(0.5 + n * 0.1, function()
				if not (u.alive and center and S.alive(rec)) then
					return
				end
				local i = ((n - 1) % math.max(1, #phones)) + 1
				local from = (phones[i] and phones[i].Parent) and phones[i].Position or (G.pos(u) + UP * 3)
				local bub = S.part({ size = Vector3.new(1.4, 0.9, 0.2), color = BUB[(n % 3) + 1], life = 0.6 })
				local to = center + UP * (1.5 + (n % 3) * 0.7) + Vector3.new(math.random(-10, 10) / 10, 0, math.random(-10, 10) / 10)
				S.fly(bub, from, to, 0.4, 4, function()
					S.fade(bub, 0.15)
				end)
				if n % 2 == 0 then
					S.show("label", to + UP * 1.5, { tx = WORDS[(n / 2 - 1) % #WORDS + 1], c = c, size = 0.7 })
				end
			end, "influencer commento")
		end
		for n = 1, 3 do
			G.after(1.0 + n * 0.3, function()
				if not (u.alive and center and S.alive(rec)) then
					return
				end
				local _, list = S.hit(u, center, 4, 2 * k, { knock = 3, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "slow", 0.8, 0.5, u)
				end
			end, "influencer chat")
		end
		-- gran finale: pioggia di cuori sul bersaglio (mira bloccata con l'avviso, 0,6 s)
		local heart
		G.after(2, function()
			if u.alive and center and S.alive(rec) then
				heart = S.ground((tgt and tgt.alive) and G.pos(tgt) or center)
				S.warn(heart, 4.5, 0.6, PINK)
			end
		end, "cuori")
		G.after(2.6, function()
			S.remove(phone)
			for i = 1, #phones do
				S.remove(phones[i])
			end
			if not (u.alive and heart and S.alive(rec)) then
				return
			end
			S.show("glyphs", heart + UP * 2, { tx = "<3", c = PINK, n = 12, mode = "burst" })
			S.show("label", heart + UP * 7, { tx = "+1000 LIKE", c = PINK, size = 1.2 })
			S.hit(u, heart, 4.5, 5 * k, { knock = 35, fx = item.fx, bag = rec })
		end, "cuori")
	end

	return {
		onSpawn = function(rec)
			live(rec)
		end,
	}
end
