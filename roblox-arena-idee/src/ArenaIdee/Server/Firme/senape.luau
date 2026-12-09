-- SENAPE (stella J, shoot): gli schizzi di senape che bruciano restano. Al primo colpo e poi ogni quarto
-- sopra il nemico compare un BARATTOLO gigante a testa in giu' che, "SQUIRT!", disegna per terra uno
-- svolazzo a zig-zag di senape, come sopra un panino (quella striscia e' l'avviso). Poi in cima si
-- accende una fiammella che corre lungo lo zig-zag come una miccia, "FSSSS!", e alla fine "PICCANTE!":
-- vampata gialla e nemico con il fumo che gli esce dalle orecchie.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUSTARD = Color3.fromRGB(225, 185, 30)
	local RED = Color3.fromRGB(210, 50, 40)
	local FLAME = Color3.fromRGB(255, 140, 30)
	local NS = 5

	local function squiggle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cM = item.colors[1] or MUSTARD
		local c = G.fxColor(item.fx, FLAME)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local pts = {}
		for i = 0, NS do
			local f = i / NS - 0.5
			local s = (i % 2 == 0) and -1 or 1
			pts[i + 1] = P + d * f * 9 + side * s * 2.6 + UP * 0.15
		end
		local bottle = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.6, 1.6), color = cM, life = 2.8 })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.8, 0.8), color = RED, life = 2.8 })
		local function putBottle(p)
			if bottle.Parent then
				bottle.CFrame = CFrame.new(p + UP * 4.6) * CFrame.Angles(0, 0, math.pi / 2)
				cap.CFrame = CFrame.new(p + UP * 2.8) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end
		putBottle(pts[1])
		S.say(bottle, "SQUIRT!", cM, 0.7)
		S.warn(P, 4, 1.4, c)
		local segs = {}
		S.anim(0.6, function(a)
			local x = a * NS
			local i = math.min(NS, math.floor(x) + 1)
			local f = x - (i - 1)
			local A, B = pts[i], pts[i + 1]
			local cur = A:Lerp(B, math.min(1, f))
			putBottle(cur)
			for j = 1, i do
				local a0 = pts[j]
				local b0 = (j < i) and pts[j + 1] or cur
				if not segs[j] then
					segs[j] = S.part({ size = Vector3.new(0.7, 0.12, 0.1), color = cM, life = 2.8 })
				end
				local len = math.max(0.1, (b0 - a0).Magnitude)
				segs[j].Size = Vector3.new(0.7, 0.12, len + 0.4)
				segs[j].CFrame = CFrame.lookAt((a0 + b0) / 2, b0)
			end
		end, function()
			S.fade(bottle, 0.3)
			S.fade(cap, 0.3)
		end)
		-- la miccia
		G.after(0.8, function()
			if not u.alive then
				return
			end
			local flame = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c, neon = true, life = 1.2 })
			S.say(flame, "FSSSS!", FLAME, 0.6)
			local seen, prev = {}, pts[1]
			S.anim(0.6, function(a)
				local x = a * NS
				local i = math.min(NS, math.floor(x) + 1)
				local cur = pts[i]:Lerp(pts[i + 1], math.min(1, x - (i - 1)))
				if flame.Parent then
					flame.CFrame = CFrame.new(cur + UP * 0.5)
					flame.Size = Vector3.new(1, 1, 1) * (1 + math.sin(a * 40) * 0.25)
				end
				if segs[i] and segs[i].Parent then
					segs[i].Color = c
				end
				S.sweep(u, prev + UP * 2.5, cur + UP * 2.5, 1.6, 2 * k, { knock = 4, burn = 1, fx = item.fx, bag = w }, seen)
				prev = cur
			end, function()
				S.remove(flame)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PICCANTE!", c = RED, size = 1.3 })
				S.fx("blast", { c = c, pos = P, r = 4 })
				local _, list = S.hit(u, P, 4, 6 * k, { knock = 16, up = 10, burn = 2, fx = item.fx, bag = w })
				for i = 1, #list do
					S.show("smoke", list[i].u, { c = Color3.fromRGB(240, 240, 240), n = 4 })
				end
				for j = 1, #segs do
					if segs[j].Parent then
						S.fade(segs[j], 0.5)
					end
				end
			end)
		end, "senape miccia")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.senapeT or -10) < 3 then
				return
			end
			w.senapeT = G.now()
			squiggle(ps, item, w)
		end,
	}
end
