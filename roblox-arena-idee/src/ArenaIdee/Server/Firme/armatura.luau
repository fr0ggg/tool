-- ARMATURA (stella D, potere): la protezione normale resta. I pezzi dell'armatura (elmo, corazza, spallacci,
-- schinieri) arrivano volando da ogni parte e si montano su di te uno a uno: "CLANK! CLANK!". Finche' la
-- porti, ogni colpo che prendi suona "DONG!". Alla fine "SGANCIO!": i pezzi tremano, sotto i nemici vicini
-- compaiono i cerchi e l'armatura si stacca di colpo, con i pezzi che volano addosso a loro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local GOLD = Color3.fromRGB(240, 190, 60)
	-- pezzo: posizione sul corpo (rispetto al centro) e grandezza
	local PIECES = {
		{ Vector3.new(0, 2.3, 0), Vector3.new(1.5, 1.4, 1.5) },
		{ Vector3.new(0, 0.4, 0), Vector3.new(2.3, 1.9, 1.3) },
		{ Vector3.new(-1.45, 1.2, 0), Vector3.new(1, 0.6, 1.3) },
		{ Vector3.new(1.45, 1.2, 0), Vector3.new(1, 0.6, 1.3) },
		{ Vector3.new(-0.5, -2.1, 0), Vector3.new(0.8, 1.4, 0.9) },
		{ Vector3.new(0.5, -2.1, 0), Vector3.new(0.8, 1.4, 0.9) },
	}

	local function suitUp(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local steel = item.colors[1] or STEEL
		local trim = G.fxColor(item.fx, item.colors[3] or GOLD)
		local list = {}
		for i = 1, #PIECES do
			local a = i * math.pi / 3
			list[i] = {
				p = S.part({ size = PIECES[i][2], color = (i == 1 or i == 2) and steel or trim, mat = "Metal", life = 9 }),
				from = G.pos(u) + Vector3.new(math.cos(a) * 14, 7, math.sin(a) * 14),
				t0 = 0.2 + i * 0.25, mode = "fly",
			}
		end
		local st = { t = 0, shake = 0, hp = u.hp or 0, dong = 0 }
		S.loop(function(dt, t)
			st.t = t
			if not (u.alive and u.root) then
				return false
			end
			local body = u.root.CFrame
			local any = false
			for i = 1, #list do
				local pc = list[i]
				if pc.mode ~= "gone" and pc.p.Parent then
					any = true
					local goal = body * CFrame.new(PIECES[i][1])
					if pc.mode == "fly" then
						local a = math.clamp((t - pc.t0) / 0.35, 0, 1)
						local pos = pc.from:Lerp(goal.Position, S.ease.inOut(a))
						pc.p.CFrame = CFrame.new(pos) * CFrame.Angles(t * 6, t * 4, 0)
						if a >= 1 then
							pc.mode = "on"
							S.show("label", goal.Position + UP * 1.5, { tx = (i % 2 == 0) and "CLANK!" or "CLONK!", c = trim, size = 0.7 })
						end
					elseif pc.mode == "on" then
						local j = st.shake * 0.25
						pc.p.CFrame = goal * CFrame.new(math.random() * j - j / 2, math.random() * j - j / 2, 0)
					end
				end
			end
			-- i colpi suonano sull'armatura
			local hp = u.hp or 0
			if hp < st.hp - 0.5 and t > 1.8 and t - st.dong > 0.4 then
				st.dong = t
				S.show("label", G.pos(u) + UP * 4, { tx = "DONG!", c = steel })
				S.fx("shieldhit", { model = u.model, pos = G.pos(u) + UP * 1.5 })
			end
			st.hp = hp
			return any
		end, 8.5)
		S.seq({
			{ 2.0, function()
				if u.alive then
					S.say(u.model, "BLINDATO!", trim, 1)
				end
			end },
			{ 6.0, function()
				if not u.alive then
					return
				end
				S.say(u.model, "SGANCIO!", trim, 0.9)
				st.shake = 1
				-- ogni pezzo sceglie un nemico vicino (si possono ripetere)
				local foes = S.targets(u.team, G.pos(u), 22)
				local done = {}
				for i = 1, #list do
					local f = foes[((i - 1) % math.max(1, #foes)) + 1]
					local base = f and S.ground(G.pos(f.u)) or S.ground(G.pos(u) + Vector3.new(math.cos(i), 0, math.sin(i)) * 9)
					list[i].land = base + Vector3.new(math.random(-10, 10) / 10, 0, math.random(-10, 10) / 10)
					local key = f and f.u or i
					if not done[key] then
						done[key] = true
						S.warn(base, 3.2, 0.8, trim)
					end
				end
			end },
			{ 6.8, function()
				for i = 1, #list do
					local pc = list[i]
					if pc.p.Parent and pc.land and pc.mode == "on" then
						pc.mode = "gone"
						S.fly(pc.p, pc.p.Position, pc.land + UP * 0.6, 0.3, 4, function()
							S.fx("thud", { pos = pc.land, r = 2 })
							if u.alive then
								local n = S.hit(u, pc.land, 3.2, 2.5 * k, { knock = 30, fx = item.fx, bag = bag })
								if n > 0 and i % 2 == 1 then
									S.show("label", pc.land + UP * 3, { tx = "DONG!", c = trim })
								end
							end
							S.fade(pc.p, 0.8)
						end, 2)
					elseif pc.p.Parent then
						S.fade(pc.p, 0.3)
					end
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
			suitUp(ps, item)
		end,
	}
end
