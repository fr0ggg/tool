-- TRICHECO (stella H, summon): la montagna di ciccia fa il carro armato come sempre, ma ogni tanto
-- cammina sulle ZANNE come i trichechi veri: le pianta nel ghiaccio e si tira avanti di peso, "HUFF!"
-- "HUFF!", tre balzi verso il nemico. Prima di ogni balzo due cerchietti mostrano dove affonderanno le
-- zanne; l'ultimo balzo finisce proprio sul nemico: "ZANNATA!", lo infilza nel ghiaccio e lo congela.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IVORY = Color3.fromRGB(240, 230, 205)
	local ICE = Color3.fromRGB(150, 220, 255)

	local function walk(me, t, rec)
		local model = me.model
		if me.zanne or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ICE)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		me.zanne = true
		S.hold(me, 2.9)
		local p0 = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(p0, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local right = Vector3.new(-d.Z, 0, d.X)
		local dist = math.max(4, (Vector3.new(P.X - p0.X, 0, P.Z - p0.Z)).Magnitude)
		me.facing = d
		-- le due zanne: seguono il muso e si abbassano quando si piantano
		local h = S.height(model)
		local tusks = {}
		for i = 1, 2 do
			tusks[i] = S.part({ shape = "Wedge", size = Vector3.new(0.4, 0.5, 2.4) * sz, color = item.colors[2] or IVORY, mat = "Marble", life = 3 })
		end
		local st = { dip = 0 }
		S.loop(function(dt, tt)
			if not (tusks[1].Parent and model.Parent and me.alive) or tt > 2.8 then
				for i = 1, 2 do
					S.remove(tusks[i])
				end
				return false
			end
			local head = S.cf(model).Position + d * (h * 0.6) + UP * (h * 0.45)
			for i = 1, 2 do
				local side = (i == 1) and 1 or -1
				tusks[i].CFrame = S.face(head + right * side * 0.5, d) * CFrame.Angles(math.rad(-25 - 50 * st.dip), 0, 0) * CFrame.new(0, 0, -1)
			end
			return true
		end, 2.9)
		S.say(model, "UORF UORF!", c, 0.6)
		for i = 1, 3 do
			local T = (i == 3) and P or S.ground(p0 + d * (dist * i / 3))
			local w0 = (i - 1) * 0.75
			-- dove affonderanno le zanne
			S.seq({ { w0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.warn(T + right * 1.2, 1.8, 0.6, c)
				S.warn(T - right * 1.2, 1.8, 0.6, c)
				if i == 3 then
					S.warn(T, 3, 0.6, c)
				end
			end }, { w0 + 0.6, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.1, function(a)
					st.dip = a
				end)
				S.fx("spikes", { c = c, pos = T, r = 2.5 })
				if i < 3 then
					S.show("label", T + UP * 4, { tx = "HUFF!", c = IVORY, size = 0.8 })
					S.hit(me, T, 2.6, 3 * k, { knock = 10, fx = item.fx, bag = rec })
				else
					S.show("label", T + UP * 5, { tx = "ZANNATA!", c = c, size = 1.2 })
					S.fx("crater", { pos = T, r = 3 })
					S.shake(T, 1)
					S.hit(me, T, 3, 7 * k, { knock = 20, up = 14, freeze = 0.8, fx = item.fx, bag = rec })
				end
				-- si tira avanti di peso fino alle zanne
				local from = me.pos
				local to = T - d * (h * 0.6)
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = from:Lerp(to, S.ease.out(a))
						me.hover = math.sin(a * math.pi) * 1.2
					end
				end, function()
					st.dip = 0
				end)
			end } })
		end
		G.after(2.8, function()
			me.zanne = nil
			me.hover = 0
		end, "tricheco")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 2.6,
				next = G.now() + 0.4,
				fn = function(me, t)
					return walk(me, t, rec)
				end,
			}
		end,
	}
end
