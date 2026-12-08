-- FRUSTA (stella C, arma): gli schiocchi normali restano. Al primo colpo e poi ogni 3, il "LAZO":
-- la frusta fa un'onda per terra fino al nemico (la riga si accende: l'avviso), schiocca "SCIAK!" e gli
-- si avvolge attorno in tre giri. Poi lo fai girare attorno a te come un martello da lancio: chi sta sulla
-- sua strada viene travolto. Al secondo giro lo lasci andare e vola via lontano: "WHEEE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(120, 75, 40)

	local function stretch(part, a, b, w)
		local len = math.max(0.1, (b - a).Magnitude)
		part.Size = Vector3.new(w, w, len)
		part.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function lasso(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, LEATHER)
		local aim = S.aim(u, ps.aim, 20)
		local t = G.nearestEnemy(u.team, aim, 8)
		if not t or (G.pos(t) - G.pos(u)).Magnitude > 20 then
			return false
		end
		local dir = G.flatDir(G.pos(u), G.pos(t))
		local dist = (G.pos(t) - G.pos(u)).Magnitude
		for i = 1, 4 do
			S.warn(S.ground(G.pos(u) + dir * dist * (i / 4)), 1.5, 0.5, c)
		end
		-- onda della frusta per terra (4 pezzi che ondeggiano)
		local segs = {}
		for i = 1, 4 do
			segs[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = LEATHER, mat = "Fabric", life = 3.2 })
		end
		local loops = {}
		local function drawWhip(a, b, wave)
			local prev = a
			for i = 1, 4 do
				local f = i / 4
				local side = Vector3.new(-dir.Z, 0, dir.X) * math.sin(f * math.pi * 2 + wave) * (1 - f) * 1.5
				local p = a:Lerp(b, f) + side
				stretch(segs[i], prev, p, 0.25)
				prev = p
			end
		end
		S.anim(0.5, function(a)
			if u.alive and t.alive then
				drawWhip(u.root.Position + UP, (u.root.Position + UP):Lerp(G.pos(t), a), a * 12)
			end
		end)
		S.seq({
			{ 0.5, function()
				if not (u.alive and t.alive) then
					for i = 1, 4 do
						S.remove(segs[i])
					end
					return
				end
				S.show("label", t, { tx = "SCIAK!", c = c })
				S.hitOne(u, t, 6 * k, { knock = 0, fx = item.fx, bag = w })
				S.status(t, "stun", 1.6, 1, u)
				for i = 1, 3 do
					loops[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.6, 2.6), color = LEATHER, transp = 0.2, life = 2 })
				end
				local seen = { [t] = true }
				local prevP = G.pos(t)
				local r = 6
				local a0 = math.atan2(G.pos(t).Z - G.pos(u).Z, G.pos(t).X - G.pos(u).X)
				S.anim(1.3, function(a)
					if not (u.alive and t.alive) then
						return
					end
					local me = G.pos(u)
					local ang = a0 + a * math.pi * 4
					local want = me + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r
					local tp = G.pos(t)
					G.pull(t, Vector3.new(want.X - tp.X, 0, want.Z - tp.Z) * 0.6)
					for i = 1, 3 do
						loops[i].CFrame = CFrame.new(tp + UP * (i - 2) * 0.8) * CFrame.Angles(0, ang * 3, math.pi / 2)
					end
					drawWhip(u.root.Position + UP, tp, 0)
					S.sweep(u, prevP, tp, 2, 5 * k, { knock = 40, fx = item.fx, bag = w }, seen)
					prevP = tp
				end, function()
					for i = 1, 4 do
						S.remove(segs[i])
					end
					for i = 1, 3 do
						S.remove(loops[i])
					end
					if u.alive and t.alive then
						local out = G.flatDir(G.pos(u), G.pos(t))
						local tang = Vector3.new(-out.Z, 0, out.X)
						G.knock(t, (out + tang).Unit * 80 + UP * 30)
						S.hitOne(u, t, 8 * k, { knock = 0, bag = w })
						S.say(G.pos(t) + UP * 3, "WHEEE!", c, 0.8)
					end
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return lasso(ps, item, w)
		end,
	}
end
