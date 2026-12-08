-- OCCHI LASER (stella C, arma): i due raggi normali restano. In piu' sopra la tua testa si accendono
-- due occhi rossi che fissano la mira ("FISSO..."), e i raggi incidono per terra due solchi paralleli
-- che si allungano in avanti. I solchi prima sono rosso scuro (avviso), poi "FWOOSH!": da tutti e due si
-- alza una fila di fiamme che brucia chi ci sta in mezzo o sopra. Le fiamme si spengono in cenere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 40, 40)
	local EMBER = Color3.fromRGB(120, 20, 15)
	local FIRE = Color3.fromRGB(255, 130, 30)

	local function scorch(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FIRE)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local base = G.pos(u)
		local from, to = 4, 30

		-- 1) due occhi rossi sopra la testa
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ size = Vector3.new(0.7, 0.7, 0.7), shape = "Ball", color = RED, neon = true, life = 2.2 })
		end
		S.say(u.model, "FISSO...", RED, 0.7)
		S.anim(2, function(a)
			if not (u.alive and u.root) then
				return
			end
			local p = G.pos(u) + UP * 3.6
			for i = 1, 2 do
				local s = 0.7 + math.sin(a * 30) * 0.15
				eyes[i].Size = Vector3.new(s, s, s)
				eyes[i].CFrame = CFrame.new(p + side * ((i == 1) and 0.5 or -0.5) + dir * 0.3)
			end
		end)

		-- 2) i solchi si allungano (rosso scuro = avviso)
		local furrows = {}
		for i = 1, 2 do
			local off = side * ((i == 1) and 0.9 or -0.9)
			furrows[i] = { off = off, part = S.part({ size = Vector3.new(0.5, 0.08, 0.2), color = EMBER, neon = true, transp = 0.2, life = 3 }) }
		end
		S.anim(0.5, function(a)
			for i = 1, 2 do
				local f = furrows[i]
				local a0 = S.ground(base + f.off + dir * from) + UP * 0.05
				local a1 = S.ground(base + f.off + dir * (from + (to - from) * a)) + UP * 0.05
				if f.part.Parent then
					f.part.Size = Vector3.new(0.5, 0.08, math.max(0.2, (a1 - a0).Magnitude))
					f.part.CFrame = CFrame.lookAt((a0 + a1) / 2, a1)
				end
			end
		end)

		-- 3) le fiamme si alzano dai solchi
		S.seq({
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.show("label", base + dir * 14 + UP * 4, { tx = "FWOOSH!", c = c })
				local a = S.ground(base + dir * from)
				local b = S.ground(base + dir * to)
				for i = 1, 2 do
					local f = furrows[i]
					if f.part.Parent then
						f.part.Color = c
						f.part.Size = Vector3.new(0.9, 2.5, f.part.Size.Z)
						f.part.CFrame = f.part.CFrame + UP * 1.2
						f.part.Transparency = 0.35
					end
					for j = 1, 3 do
						S.fx("poof", { pos = a:Lerp(b, j / 4) + f.off, r = 1.5, c = c })
					end
				end
				S.line(u, a, b, 1.6, 6 * k, { knock = 12, burn = 2, fx = item.fx, bag = w })
			end },
			{ 1.8, function()
				for i = 1, 2 do
					local f = furrows[i]
					if f.part.Parent then
						f.part.Color = Color3.fromRGB(60, 55, 50)
						f.part.Size = Vector3.new(0.6, 0.08, f.part.Size.Z)
						f.part.CFrame = f.part.CFrame - UP * 1.2
						S.fade(f.part, 1)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w then
				return
			end
			scorch(ps, item, w)
		end,
	}
end
