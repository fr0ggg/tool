-- SPARASCHIUMA (stella K, shoot): gli spruzzi di schiuma che incollano restano. Al primo colpo e poi ogni
-- quattro il cannone fa "SCHIUMA EXTRA!": attorno al nemico la schiuma sale a spirale, giro dopo giro,
-- come un enorme cono gelato morbido che lo tiene incollato (cerchio giallo = avviso). In cima cade dal
-- cielo una CILIEGINA rossa: "TOC!", gli rimbalza in testa, e la torre di schiuma scoppia in un "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(250, 250, 240)
	local YELLOW = Color3.fromRGB(255, 225, 90)
	local CHERRY = Color3.fromRGB(220, 30, 50)
	local NR = 6

	local function swirl(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cF = item.colors[1] or FOAM
		local c = G.fxColor(item.fx, item.colors[2] or YELLOW)
		local P = S.ground(G.pos(e))
		S.say(u.model, "SCHIUMA EXTRA!", c, 0.7)
		S.warn(P, 3.5, 1.5, c)
		local rings = {}
		for i = 1, NR do
			G.after(0.1 * i, function()
				local r = 3.4 - 0.45 * i
				local off = Vector3.new(math.cos(i * 1.7), 0, math.sin(i * 1.7)) * 0.35
				local p = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = (i % 2 == 0) and cF or c, mat = "SmoothPlastic", life = 2.4, cf = CFrame.new(P + off + UP * (0.5 + 0.85 * i)) })
				rings[i] = p
				S.anim(0.2, function(a)
					if p.Parent then
						local s = 0.5 + (2 * r - 0.5) * S.ease.back(a)
						p.Size = Vector3.new(s, 1.3, s)
					end
				end)
			end, "sparaschiuma")
		end
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "INCOLLATO!", c = c, size = 0.9 })
				local _, list = S.hit(u, P, 3.5, 4 * k, { knock = 0, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.2, 1, u)
				end
			end },
			{ 0.9, function()
				local top = P + UP * (1.2 + 0.85 * NR)
				local cherry = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = CHERRY, life = 1.6 })
				local stem = S.part({ size = Vector3.new(0.15, 1, 0.15), color = Color3.fromRGB(60, 140, 50), life = 1.6 })
				S.anim(0.6, function(a)
					local pos = top + UP * (16 * (1 - a * a))
					cherry.CFrame = CFrame.new(pos)
					stem.CFrame = CFrame.new(pos + UP * 0.9) * CFrame.Angles(0, 0, 0.3)
				end, function()
					S.say(top + UP * 2, "CILIEGINA!", CHERRY, 0.5)
					S.fly(cherry, top, P + UP * 2.5, 0.25, 2)
					S.fade(stem, 0.2)
				end)
			end },
			{ 1.75, function()
				for i = 1, #rings do
					if rings[i] and rings[i].Parent then
						S.fade(rings[i], 0.25)
					end
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOC! PLOF!", c = CHERRY, size = 1.3 })
				S.show("confetti", P + UP * 3, { c = cF, c2 = c, n = 14 })
				S.fx("poof", { c = cF, pos = P + UP * 2, r = 4 })
				S.hit(u, P, 3.8, 8 * k, { knock = 16, up = 10, stun = 0.5, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			swirl(ps, item, w)
		end,
	}
end
