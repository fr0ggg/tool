-- TORCIA (stella G, melee): i colpi di fiamma normali restano. Al primo colpo e poi ogni quattro,
-- "ACCAMPAMENTO!": quattro torce volano dalla tua e si piantano per terra ai quattro angoli attorno al
-- nemico, e fra loro si disegna un quadrato (l'avviso). Poi le fiamme corrono da una torcia all'altra e
-- chiudono il recinto di fuoco; infine le quattro torce si piegano verso il centro: "FALO'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local FIRE = Color3.fromRGB(255, 140, 30)

	local function camp(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FIRE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = 4.5
		local corners = { P + (d + side) * H, P + (d - side) * H, P + (-d - side) * H, P + (-d + side) * H }
		local sticks, flames = {}, {}
		S.say(u.model, "ACCAMPAMENTO!", c, 0.9)
		S.warn(P, H + 1, 1.2, c)
		for i = 1, 4 do
			local B = S.ground(corners[i])
			corners[i] = B
			sticks[i] = S.part({ size = Vector3.new(0.4, 3, 0.4), color = item.colors[1] or WOOD, mat = "Wood", life = 2.6 })
			flames[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c, neon = true, life = 2.6 })
			local from = G.pos(u) + UP * 2
			S.anim(0.45, function(a)
				if sticks[i].Parent then
					local p = from:Lerp(B + UP * 1.5, a) + UP * (6 * 4 * a * (1 - a))
					sticks[i].CFrame = CFrame.new(p) * CFrame.Angles(a * 9, 0, 0)
					flames[i].CFrame = sticks[i].CFrame * CFrame.new(0, 1.8, 0)
				end
			end, function()
				if sticks[i].Parent then
					sticks[i].CFrame = CFrame.new(B + UP * 1.5)
					flames[i].CFrame = CFrame.new(B + UP * 3.3)
					S.fx("thud", { pos = B, r = 1 })
				end
				S.part({ size = Vector3.new(0.6, 0.1, H * 2), color = c, neon = true, transp = 0.55, life = 0.75,
					cf = CFrame.lookAt((B + corners[i % 4 + 1]) / 2 + UP * 0.08, corners[i % 4 + 1] + UP * 0.08) })
			end)
		end
		S.seq({
			-- le fiamme chiudono il recinto
			{ 1.2, function()
				if not u.alive then
					return
				end
				for i = 1, 4 do
					local a, b = corners[i], corners[i % 4 + 1]
					local wall = S.part({ size = Vector3.new(0.5, 0.2, H * 2), color = c, neon = true, transp = 0.25, life = 1.4,
						cf = CFrame.lookAt((a + b) / 2 + UP * 0.1, b + UP * 0.1) })
					S.anim(0.25, function(x)
						if wall.Parent then
							wall.Size = Vector3.new(0.5, 0.2 + 2.3 * x, H * 2 * x)
							wall.CFrame = CFrame.lookAt(a:Lerp(b, x / 2) + UP * (0.1 + 1.15 * x), b + UP * (0.1 + 1.15 * x))
						end
					end)
					S.fade(wall, 1.4)
				end
				S.show("label", P + UP * 5, { tx = "FUOCO!", c = c, size = 1 })
				S.hit(u, P, H + 1, 5 * k, { knock = 0, burn = 2, fx = item.fx, bag = w })
				S.warn(P, 3.5, 0.7, c)
			end },
			-- le torce si piegano al centro: FALO'!
			{ 1.9, function()
				if not u.alive then
					return
				end
				for i = 1, 4 do
					if sticks[i].Parent then
						local B = corners[i]
						S.anim(0.15, function(a)
							if sticks[i].Parent then
								local tilt = CFrame.lookAt(B, P) * CFrame.Angles(-a * 1.1, 0, 0)
								sticks[i].CFrame = tilt * CFrame.new(0, 1.5, 0)
								flames[i].CFrame = tilt * CFrame.new(0, 3.3, 0)
							end
						end)
					end
				end
				G.after(0.15, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "FALO'!", c = c, size = 1.3 })
					S.boom(u, P, 3.5, 7 * k, { knock = 30, up = 30, burn = 1.5, fx = item.fx, bag = w, c = c })
					for i = 1, 4 do
						S.fade(sticks[i], 0.4)
						S.fade(flames[i], 0.4)
					end
				end, "torcia")
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			camp(ps, item, w)
		end,
	}
end
