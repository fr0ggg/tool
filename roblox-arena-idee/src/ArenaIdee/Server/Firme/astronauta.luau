-- ASTRONAUTA (stella C, potere): la gravita' lunare resta (salti altissimi e lenti). In piu' parte la
-- PASSEGGIATA SPAZIALE: "GRAVITA' ZERO!", un anello viola si allarga attorno a te (avviso) e chi ci
-- resta dentro si stacca da terra legato a te da un cavo di sicurezza bianco, mentre sassolini e
-- stelline ti girano attorno. Tu galleggi in alto, sopra la testa parte il conto alla rovescia
-- "3, 2, 1"; a terra si accende il cerchio d'atterraggio e giu' col pestone: i cavi si tendono, tutti
-- ricadono di colpo e nel punto dell'impatto pianti la tua bandierina: "BASE CONQUISTATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(150, 110, 255)
	local CABLE = Color3.fromRGB(245, 245, 250)
	local ROCK = Color3.fromRGB(150, 145, 160)

	local function walk(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or CABLE
		local c2 = item.colors[2] or Color3.fromRGB(255, 140, 40)
		local c = G.fxColor(item.fx, VIOLET)
		local R = 13 * math.clamp(item.size or 1, 0.8, 1.5)
		local p0 = S.ground(G.pos(u))

		-- 1) avviso: anello viola che si allarga
		S.say(u.model, "GRAVITA' ZERO!", c, 1)
		S.warn(p0, R, 0.8, c)
		S.show("ring", p0, { c = c, r = R, n = 2 })

		local st = { cables = {}, bits = {} }
		S.seq({
			-- 2) tutti su, legati al cavo
			{ 0.8, function()
				if not (u.alive and u.root) then
					return
				end
				G.motion(u, "impulse", UP * 45)
				local list = G.targets(u.team, G.pos(u), R)
				for i = 1, math.min(3, #list) do
					local o = list[i].u
					S.status(o, "lift", 1.8, 1, u)
					G.knock(o, UP * 28)
					st.cables[#st.cables + 1] = { u = o, p = S.part({ size = Vector3.new(0.15, 0.15, 1), color = CABLE, neon = true, life = 3 }) }
				end
				for i = 1, 5 do
					local isStar = i % 2 == 0
					st.bits[i] = S.part({ size = isStar and Vector3.new(0.5, 0.5, 0.5) or Vector3.new(0.8, 0.6, 0.7), shape = isStar and "Ball" or nil, color = isStar and Color3.fromRGB(255, 240, 150) or ROCK, neon = isStar, mat = isStar and nil or "Slate", life = 3 })
				end
				S.show("count", u.model, { n = 3, tx = "GIU'!", c = c })
				S.loop(function(dt, t)
					if not (u.alive and u.root) or t > 2.3 then
						return false
					end
					local me = u.root.Position
					for i = 1, #st.cables do
						local cb = st.cables[i]
						if cb.p.Parent and cb.u.alive then
							local q = G.pos(cb.u)
							local len = (q - me).Magnitude
							cb.p.Size = Vector3.new(0.15, 0.15, math.max(0.5, len))
							cb.p.CFrame = CFrame.lookAt((me + q) / 2, q)
						elseif cb.p.Parent then
							S.remove(cb.p)
						end
					end
					for i = 1, #st.bits do
						local b = st.bits[i]
						if b.Parent then
							local a = t * 1.6 + i * math.pi * 2 / 5
							b.CFrame = CFrame.new(me + Vector3.new(math.cos(a) * 4, math.sin(t * 2 + i) * 1.2, math.sin(a) * 4)) * CFrame.Angles(t, t * 2, 0)
						end
					end
					return true
				end, 2.4)
			end },
			-- 3) cerchio d'atterraggio
			{ 2.5, function()
				if not (u.alive and u.root) then
					return
				end
				st.land = S.ground(G.pos(u))
				S.say(u.model, "ATTERRAGGIO!", c2, 0.8)
				S.warn(st.land, 9, 0.7, c2)
				for i = 1, #st.bits do
					S.fade(st.bits[i], 0.4)
				end
			end },
			{ 3, function()
				if u.alive and u.root and st.land then
					G.motion(u, "dash", (st.land + UP * 3 - G.pos(u)) / 0.2, 0.2)
				end
			end },
			-- 4) pestone: i cavi tirano giu', si pianta la bandierina
			{ 3.2, function()
				for i = 1, #st.cables do
					local cb = st.cables[i]
					if cb.u.alive and st.land then
						G.knock(cb.u, G.flatDir(G.pos(cb.u), st.land) * 25 - UP * 70)
					end
					S.fade(cb.p, 0.2)
				end
				if not (u.alive and st.land) then
					return
				end
				local land = st.land
				S.fx("quake", { pos = land, r = 9 })
				S.fx("crater", { pos = land, r = 4 })
				S.shake(land, 2)
				S.show("label", land + UP * 5, { tx = "TUMP!", c = c2 })
				-- colpiti: chi e' nel cerchio piu' chi e' legato al cavo (anche se e' ancora per aria)
				local seen, list = {}, {}
				for i = 1, #st.cables do
					local o = st.cables[i].u
					if o.alive and not seen[o] then
						seen[o] = true
						list[#list + 1] = o
					end
				end
				local near = G.targets(u.team, land, 9)
				for i = 1, #near do
					if not seen[near[i].u] then
						seen[near[i].u] = true
						list[#list + 1] = near[i].u
					end
				end
				for i = 1, #list do
					S.hitOne(u, list[i], 9 * k, { knock = 35, fx = item.fx, bag = bag })
				end
				local flag = S.prop("sign_held", "flag", { c1, c2, c }, 4)
				S.place(flag, CFrame.new(land + G.flatDir(land, land + u.root.CFrame.RightVector) * 2.5))
				S.grow(flag, 0.2, 1, 0.3)
				S.remove(flag, 2.6)
				S.seq({ { 0.4, function()
					if flag.Parent then
						S.say(flag, "BASE CONQUISTATA!", c1, 1.2)
						S.show("sparkle", flag, { c = c2, n = 8 })
					end
				end } })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			walk(ps, item)
		end,
	}
end
