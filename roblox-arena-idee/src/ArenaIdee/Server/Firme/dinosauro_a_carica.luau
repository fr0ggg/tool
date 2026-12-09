-- DINOSAURO A CARICA (stella R, summon): i due dinosauretti di latta che mordicchiano le caviglie restano. Ogni
-- tanto pero' uno vuole fare paura sul serio: la chiavetta gira "CRIC CRIC!" e lui avanza verso il nemico a tre
-- saltelli di latta (ogni atterraggio ha il suo cerchietto). A ogni salto ruggisce, e il ruggito cresce: prima
-- un "roar." piccolo piccolo, poi "Roar!", e all'ultimo salto, proprio sul nemico, un "ROOOAAARRR!!" enorme che
-- fa tremare tutto e lo spinge via. Poi la carica finisce: "tic... tic...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIN = Color3.fromRGB(110, 190, 90)
	local KEY = Color3.fromRGB(230, 190, 60)

	local function roar(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cT = item.colors[1] or TIN
		local c = G.fxColor(item.fx, cT)
		S.hold(me, 2.9)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h = math.max(S.height(model), 0.6)
		local key = S.part({ size = Vector3.new(0.15, 0.8, 0.8), color = KEY, mat = "Metal", life = 2.9 })
		local st = { spin = 0, fast = 14 }
		S.loop(function(dt, tt)
			if not (key.Parent and model.Parent and me.alive) then
				return false
			end
			st.spin = st.spin + (dt or 0.03) * st.fast
			key.CFrame = S.face(me.pos + UP * (me.hover + h + 0.4) - d * 0.3, d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.spin, 0, 0)
			return tt < 2.85
		end, 2.9)
		S.say(model, "CRIC CRIC!", KEY, 0.5)
		local stops = { A:Lerp(P, 0.4), A:Lerp(P, 0.72), P }
		local texts = { "roar.", "Roar!", "ROOOAAARRR!!" }
		local radii = { 2.5, 3, 4.5 }
		local dmg = { 2, 3, 8 }
		for i = 1, 3 do
			local t0 = 0.55 + (i - 1) * 0.55
			G.after(t0 - 0.15, function()
				if S.alive(rec) then
					S.warn(stops[i], radii[i], 0.6, c)
				end
			end, "dinosauro_a_carica avviso")
			G.after(t0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = me.pos
				S.anim(0.4, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(stops[i], a))
						me.hover = math.sin(a * math.pi) * (1.5 + i)
					end
				end, function()
					me.hover = 0
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.pose(model, "Jaw", CFrame.Angles(math.rad(35), 0, 0), 0.08)
					S.show("label", stops[i] + UP * (3 + i * 1.5), { tx = texts[i], c = cT, size = 0.5 + i * 0.35 })
					local opts = { knock = (i == 3) and 16 or 3, fx = item.fx, bag = rec }
					if i == 3 then
						opts.up = 8
						S.shake(stops[i], 1.4)
						S.show("ring", stops[i] + UP * 0.5, { c = cT, r = 7, n = 3 })
					end
					S.hit(me, stops[i], radii[i], dmg[i] * k, opts)
					G.after(0.2, function()
						if model.Parent then
							S.pose(model, "Jaw", CFrame.new(), 0.1)
						end
					end, "dinosauro_a_carica bocca")
				end)
			end, "dinosauro_a_carica salto")
		end
		S.seq({
			{ 2.3, function()
				st.fast = 3
				if me.alive and model.Parent then
					S.say(model, "tic... tic...", KEY, 0.6)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 6, range = 28, pause = 2.9, next = G.now() + 0.4, fn = function(me, t)
				return roar(me, t, rec)
			end }
		end,
	}
end
