-- PUGNO MEGATONICO (stella Q, melee): i pugni normali restano. Al primo colpo e poi ogni terzo il guantone
-- accanto a te comincia a CRESCERE e a tremare, e a ogni scatto dice quanto pesa: "UN GRAMMO...",
-- "UN CHILO...", "UNA TONNELLATA...", "MEGATONNELLATA!". Il cerchio sotto il nemico e' l'avviso: poi il
-- guantone gigante parte dritto, "TUMP!", e lo spedisce lontano. Dove atterra spunta un cartello di legno:
-- "QUARTIERE ACCANTO". Il guantone si sgonfia con un "pfff..." e torna normale.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 35, 40)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local STEPS = { { 0, 1, "UN GRAMMO..." }, { 0.35, 1.5, "UN CHILO..." }, { 0.7, 2.1, "UNA TONNELLATA..." }, { 1.05, 3, "MEGATONNELLATA!" } }

	local function mega(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local L = 3.2
		local glove = S.model(item, { height = 1.6 })
		S.remove(glove, L)
		local st = { shake = 0, P = nil, fly = nil }
		S.loop(function(dt, t)
			if not (glove.Parent and u.alive) then
				return false
			end
			local tp = st.P or G.pos(e)
			local d = G.flatDir(G.pos(u), tp)
			local side = Vector3.new(-d.Z, 0, d.X)
			local p = st.fly or (G.pos(u) + UP * 2.5 + side * 2.5 - d * 0.5)
			p = p + Vector3.new(math.sin(t * 55), math.cos(t * 47), 0) * st.shake
			S.place(glove, CFrame.lookAt(p, p + d))
			return true
		end, L)
		for i = 1, #STEPS do
			local s = STEPS[i]
			S.seq({ { s[1], function()
				if not glove.Parent then
					return
				end
				local prev = (i > 1) and STEPS[i - 1][2] or 0.6
				S.grow(glove, prev, s[2], 0.25)
				st.shake = 0.05 + i * 0.07
				S.say(glove, s[3], (i == 4) and c or cR, 0.5)
				if i == 4 then
					S.shake(G.pos(u), 0.6)
				end
			end } })
		end
		S.seq({
			{ 0.9, function()
				if not (u.alive and e.alive) then
					return
				end
				st.P = S.ground(G.pos(e))
				S.warn(st.P, 4.5, 1, c)
			end },
			{ 1.75, function()
				if not (st.P and glove.Parent) then
					return
				end
				local from = S.cf(glove).Position
				local to = st.P + UP * 3
				S.anim(0.15, function(a)
					st.fly = from:Lerp(to, a)
				end)
			end },
			{ 1.9, function()
				if not (st.P and u.alive) then
					return
				end
				local P = st.P
				S.show("label", P + UP * 7, { tx = "TUMP!", c = c, size = 1.5 })
				S.fx("blast", { c = c, pos = P + UP * 2, r = 5 })
				S.shake(P, 1)
				S.hit(u, P, 4.5, 14 * k, { knock = 70, up = 30, stun = 0.4, fx = item.fx, bag = w })
				-- il cartello dove atterra il nemico
				local d = G.flatDir(G.pos(u), P)
				local S0 = S.ground(P + d * 12)
				local pole = S.part({ size = Vector3.new(0.4, 5, 0.4), color = WOOD, mat = "Wood", cf = CFrame.new(S0 + UP * 2.5), life = 1.3 })
				local board = S.part({ size = Vector3.new(5, 1.4, 0.3), color = WOOD, mat = "Wood", cf = S.face(S0 + UP * 4.5, -d), life = 1.3 })
				S.say(board, "QUARTIERE ACCANTO", Color3.fromRGB(255, 240, 200), 1.1)
			end },
			{ 2.25, function()
				if not glove.Parent then
					return
				end
				st.shake = 0
				st.fly = nil
				S.say(glove, "pfff...", cR, 0.6)
				S.grow(glove, 3, 1, 0.5)
			end },
			{ 2.9, function()
				if glove.Parent then
					S.fade(glove, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			mega(ps, item, w)
		end,
	}
end
