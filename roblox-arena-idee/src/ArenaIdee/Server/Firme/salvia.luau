-- SALVIA (stella S, buff): come sempre la salvia ti salva da veleni, fuoco e brutti stati. In piu' tre
-- FOGLIE di salvia grigioverdi e vellutate ti girano attorno e ti strofinano via le nuvolette grigie del
-- malumore: "VIA I MUSONI!". Le nuvolette salgono sopra di te... e le foglie, una alla volta, le prendono
-- e le scagliano col colpo di frusta del gambo sul nemico (un cerchio per ognuna): "POF! POF!". L'ultima,
-- la piu' grossa, "TIENILI TU!", lo lascia lento e imbronciato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAGE = Color3.fromRGB(150, 170, 145)
	local VEIN = Color3.fromRGB(205, 215, 195)
	local GREY = Color3.fromRGB(120, 120, 130)
	local NL = 3

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SAGE
		local cV = item.colors[2] or VEIN
		local c = G.fxColor(item.fx, cV)
		local L = 3
		local leaves, clouds = {}, {}
		for i = 1, NL do
			leaves[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.35, 3.4), color = cS, mat = "Fabric", life = L })
			clouds[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.1, 1.4) * (i == NL and 1.5 or 1), color = GREY, mat = "SmoothPlastic", life = L })
		end
		-- ang = giro delle foglie; flick[i] = colpo della foglia i; up = quanto sono salite le nuvolette; gone[i] = lanciata
		local st = { ang = 0, flick = { 0, 0, 0 }, up = 0, gone = {} }
		S.loop(function(dt, t)
			if not (leaves[1].Parent and u.alive and u.root) then
				return false
			end
			st.ang = st.ang + dt * 5
			local C = G.pos(u)
			for i = 1, NL do
				local a = st.ang + (i - 1) * math.pi * 2 / NL
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local p = C + out * 3 + UP * (0.5 + math.sin(t * 6 + i) * 0.4)
				leaves[i].CFrame = CFrame.lookAt(p, p + out:Cross(UP)) * CFrame.Angles(-0.5 - st.flick[i] * 1.6, 0, 0)
				if not st.gone[i] then
					local q = C + UP * (1 + 4 * st.up) + Vector3.new(math.cos(a * 0.5 + i * 2), 0, math.sin(a * 0.5 + i * 2)) * (1.5 * st.up)
					clouds[i].CFrame = CFrame.new(q)
				end
			end
			return true
		end, L)
		S.say(u.model, "VIA I MUSONI!", cS, 0.7)
		S.show("sparkle", u, { c = cV, n = 8 })
		S.anim(0.4, function(a)
			st.up = S.ease.out(a)
		end)
		for i = 1, NL do
			local big = (i == NL)
			local Q
			S.seq({
				{ 0.4 + (i - 1) * 0.5, function()
					if not u.alive then
						return
					end
					local t = e.alive and e or S.enemy(u, 45)
					Q = S.ground(t and G.pos(t) or G.pos(e))
					S.warn(Q, big and 4 or 3, 0.65, c)
				end },
				{ 0.5 + (i - 1) * 0.5, function()
					if not (Q and clouds[i].Parent) then
						return
					end
					st.gone[i] = true
					S.anim(0.25, function(a)
						st.flick[i] = math.sin(a * math.pi)
					end)
					S.fly(clouds[i], clouds[i].Position, Q + UP * 1.2, 0.5, 6)
				end },
				{ 1.06 + (i - 1) * 0.5, function()
					if not (Q and u.alive) then
						return
					end
					S.fade(clouds[i], 0.2)
					S.show("smoke", Q + UP, { c = GREY, n = big and 8 or 4 })
					if big then
						S.show("label", Q + UP * 6, { tx = "TIENILI TU!", c = cS, size = 1.2 })
						S.hit(u, Q, 4, 7 * k, { knock = 14, up = 8, slow = 2.5, fx = item.fx, bag = bag })
					else
						S.show("label", Q + UP * 5, { tx = "POF!", c = GREY, size = 1 })
						S.hit(u, Q, 3, 3 * k, { knock = 6, fx = item.fx, bag = bag })
					end
				end },
			})
		end
		S.seq({
			{ 2.4, function()
				for i = 1, NL do
					S.fade(leaves[i], 0.35)
				end
				if u.alive then
					S.show("sparkle", u, { c = cS, n = 6 })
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
			G.after(0.2, function()
				go(ps, item)
			end, "salvia")
		end,
	}
end
