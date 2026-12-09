-- GIRO IN MONGOLFIERA (stella R, mount): il giro panoramico che lancia stelline resta. Ogni tanto dal cestello
-- grida "ORMEGGIO!" e butta giu' la cima col picchetto: "TOC!", si pianta accanto al nemico (il cerchio e'
-- l'avviso) e il cappio di corda gli si stringe attorno. "SU!": la mongolfiera da' uno strattone e lo
-- solleva in cielo come un passeggero in piu'. Poi "MOLLA!": la corda si scioglie e lui torna giu', "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(205, 170, 110)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local NR = 6

	local function moor(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or Color3.fromRGB(255, 120, 60)
		local cB = item.colors[2] or Color3.fromRGB(255, 170, 40)
		local c = G.fxColor(item.fx, cA)
		S.hold(me, 3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local stake = P + side * 2.4
		local L = 3
		local rope = S.part({ size = Vector3.new(0.25, 0.25, 1), color = ROPE, mat = "Fabric", life = L })
		local peg = S.part({ size = Vector3.new(0.6, 2, 0.6), color = WOOD, mat = "Wood", life = L })
		local ring = {}
		for i = 1, NR do
			ring[i] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = ROPE, mat = "Fabric", life = L })
		end
		-- st.peg: dov'e' il picchetto; st.r: raggio del cappio (0 = ancora arrotolato); st.c: centro del cappio
		local st = { peg = S.cf(model).Position, r = 0, c = P + UP * 2 }
		S.loop(function()
			if not peg.Parent then
				return false
			end
			local B = S.cf(model).Position
			peg.CFrame = CFrame.new(st.peg + UP * 0.5)
			local to = st.r > 0 and st.c or st.peg
			local len = math.max(0.5, (to - B).Magnitude)
			rope.Size = Vector3.new(0.25, 0.25, len)
			rope.CFrame = CFrame.lookAt((B + to) / 2, to)
			local r = math.max(st.r, 0.01)
			for i = 1, NR do
				local a = i * 2 * math.pi / NR
				local seg = 2 * r * math.sin(math.pi / NR) + 0.3
				ring[i].Size = Vector3.new(0.3, 0.3, seg)
				ring[i].CFrame = CFrame.new(st.c) * CFrame.Angles(0, a, 0) * CFrame.new(r * math.cos(math.pi / NR), 0, 0)
				ring[i].Transparency = st.r > 0 and 0 or 1
			end
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "ORMEGGIO!", cB, 0.8)
		S.warn(P, 4, 1.1, c)
		local from = st.peg
		S.anim(0.5, function(a)
			st.peg = from:Lerp(stake, a * a)
		end, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.show("label", stake + UP * 3, { tx = "TOC!", c = WOOD, size = 0.7 })
			S.hit(me, P, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = rec })
		end)
		S.seq({
			{ 0.6, function()
				S.anim(0.5, function(a)
					st.r = 5 - 3.6 * S.ease.out(a)
					if t.alive then
						st.c = G.pos(t)
					end
				end)
			end },
			{ 1.2, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SU!", c = cB, size = 1.1 })
				S.hit(me, P, 4, 7 * k, { knock = 4, up = 42, fx = item.fx, bag = rec })
				S.anim(1, function()
					if t.alive then
						st.c = G.pos(t)
					end
				end)
				S.warn(P, 4, 1.1, c)
			end },
			{ 2.2, function()
				st.r = 0
				S.show("label", st.c + UP * 3, { tx = "MOLLA!", c = cA, size = 0.9 })
			end },
			{ 2.35, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local G0 = P
				S.show("label", G0 + UP * 4, { tx = "PLOF!", c = cA, size = 1 })
				S.show("smoke", G0, { c = Color3.fromRGB(230, 220, 200), n = 6 })
				S.hit(me, G0, 5, 6 * k, { knock = 12, stun = 0.5, fx = item.fx, bag = rec })
			end },
			{ 2.6, function()
				S.fade(peg, 0.3)
				S.fade(rope, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 32,
				pause = 3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return moor(me, t, rec)
				end,
			}
		end,
	}
end
