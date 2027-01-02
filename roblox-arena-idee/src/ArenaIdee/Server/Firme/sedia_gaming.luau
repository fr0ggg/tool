-- SEDIA DA GAMING (stella O, mount): sfreccia sulle rotelline come sempre. Ogni tanto pero' inchioda, si
-- mette comoda, "RECLINO TUTTO!", e dal davanti spara fuori il POGGIAPIEDI estensibile: un pezzo, due,
-- tre, sempre piu' lungo lungo la corsia accesa, finche' "PEDATA!" spinge via chi c'e' in fondo. Poi il
-- CUSCINO CERVICALE si sgancia dallo schienale, vola in testa al nemico ("PUF!", il cerchio avvisa) e lui
-- si fa un pisolino: "PISOLINO...". Il poggiapiedi rientra: "CHE COMODITA'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAD = Color3.fromRGB(30, 30, 35)

	local function relax(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cN = item.colors[2] or Color3.fromRGB(255, 50, 70)
		local c = G.fxColor(item.fx, cN)
		S.hold(me, 2.8)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local reach = math.max(6, (P - A).Magnitude + 2)
		local L = 2.8
		local plates = {}
		for i = 1, 3 do
			plates[i] = S.part({ size = Vector3.new(2.2 - i * 0.25, 0.35, 1), color = (i == 3) and cN or PAD, mat = "Fabric", life = L })
		end
		local lane = S.part({ size = Vector3.new(2.6, 0.08, reach), color = c, neon = true, transp = 0.6, cf = S.face(A + d * (reach / 2 + 1) + UP * 0.06, d), life = 0.9 })
		local h = S.height(model)
		local pillow = S.part({ size = Vector3.new(1.8, 0.9, 0.9), color = cN, mat = "Fabric", life = L })
		local st = { ext = 0, pil = true }
		S.loop(function()
			if not (pillow.Parent and S.alive(rec)) then
				return false
			end
			local base = A + d * 1.4 + UP * 1.2
			local seg = (reach / 3) * st.ext
			for i = 1, 3 do
				local len = math.max(0.4, seg)
				plates[i].Size = Vector3.new(2.2 - i * 0.25, 0.35, len)
				plates[i].CFrame = S.face(base + d * (seg * (i - 1) + len / 2), d)
			end
			if st.pil then
				pillow.CFrame = S.face(A - d * 0.6 + UP * (h + 0.3), d)
			end
			return true
		end, L)
		S.say(model, "RECLINO TUTTO!", cN, 0.7)
		S.warn(P, 3, 0.75, c)
		S.seq({
			{ 0.3, function()
				S.show("label", A + UP * (h + 3), { tx = "CLIC... CLIC...", c = PAD, size = 0.6 })
				S.anim(0.4, function(a)
					st.ext = 0.6 * a
				end)
			end },
			{ 0.75, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.1, function(a)
					st.ext = 0.6 + 0.4 * a
				end)
				S.show("label", P + UP * 5, { tx = "PEDATA!", c = cN, size = 1.2 })
				S.line(me, A + d * 1.4, A + d * (reach + 1.4), 1.6, 7 * k, { knock = 22, fx = item.fx, bag = rec })
			end },
			{ 0.95, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				P = S.ground(t.alive and G.pos(t) or P)
				S.warn(P, 3.6, 0.65, c)
				S.say(pillow, "CUSCINO CERVICALE!", cN, 0.6)
				st.pil = false
				S.fly(pillow, pillow.Position, P + UP * 2, 0.6, 8, nil, 2)
			end },
			{ 1.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "PUF!", c = Color3.fromRGB(255, 255, 255), size = 1.1 })
				S.show("props", P + UP * 2, { mode = "ball", c = Color3.fromRGB(250, 250, 250), n = 8, size = 0.3 })
				local _, list = S.hit(me, P, 3.6, 6 * k, { knock = 4, fx = item.fx, bag = rec })
				for j = 1, #list do
					S.status(list[j].u, "sleep", 1.2)
				end
				S.say(P + UP * 3.5, "PISOLINO...", cN, 0.8)
				S.fade(pillow, 0.6)
			end },
			{ 2.1, function()
				if model.Parent then
					S.say(model, "CHE COMODITA'!", cN, 0.5)
				end
				S.anim(0.4, function(a)
					st.ext = 1 - a
				end, function()
					for i = 1, 3 do
						S.fade(plates[i], 0.2)
					end
				end)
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
				every = 6,
				range = 24,
				pause = 2.8,
				next = G.now() + 0.3,
				fn = function(me, t)
					return relax(me, t, rec)
				end,
			}
		end,
	}
end
