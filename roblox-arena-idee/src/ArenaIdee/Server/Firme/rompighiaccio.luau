-- ROMPIGHIACCIO (stella H, cavalcatura): la nave sfonda tutto come sempre. Ogni tanto si ferma e suona la
-- sirena ("TUUUUU!"): sotto il nemico il prato gela in un laghetto di ghiaccio (cerchio azzurro) e si
-- crepa a raggiera, "CRIC... CRAC...". Poi "CRASH!": il lago si rompe in cinque lastroni che si
-- impennano di colpo come un fiore, sbalzando in aria chi c'era sopra e lasciandolo congelato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(190, 235, 255)
	local CRACK = Color3.fromRGB(40, 110, 200)
	local N = 5

	local function lake(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local ice = G.fxColor(item.fx, ICE)
		me.busy = true
		S.hold(me, 2.4)
		me.facing = G.flatDir(me.pos, G.pos(t))
		local top = G.pos(me) + UP * (S.height(model) + 1)
		S.say(model, "TUUUUU!", item.colors[1] or CRACK, 0.9)
		S.show("smoke", top, { c = Color3.fromRGB(230, 230, 230), n = 6 })
		S.show("ring", G.pos(me), { c = ice, r = 10, dur = 0.5 })
		local P = S.ground(G.pos(t))
		S.warn(P, 5.5, 1.1, ice)
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), cf = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2), color = ice, mat = "Ice", transp = 0.15, life = 1.4 })
		S.anim(0.35, function(a)
			if disc.Parent then
				local d = 1 + 10 * S.ease.out(a)
				disc.Size = Vector3.new(0.3, d, d)
			end
		end)
		-- crepe a raggiera, una alla volta
		for i = 1, N do
			G.after(0.35 + i * 0.12, function()
				if not disc.Parent then
					return
				end
				local a = i * math.pi * 2 / N
				local d = Vector3.new(math.cos(a), 0, math.sin(a))
				local mid = P + d * 2.6 + UP * 0.35
				S.part({ size = Vector3.new(0.15, 0.08, 5), cf = CFrame.lookAt(mid, mid + d), color = CRACK, neon = true, life = 0.9 })
				if i == 2 then
					S.show("label", P + UP * 4, { tx = "CRIC...", c = CRACK, size = 0.7 })
				elseif i == N then
					S.show("label", P + UP * 5, { tx = "CRAC...", c = CRACK, size = 0.9 })
				end
			end, "crepe")
		end
		-- il lago si spacca: i lastroni si impennano
		G.after(1.15, function()
			S.remove(disc)
			if not (S.alive(rec) and me.alive) then
				me.busy = nil
				return
			end
			local floes = {}
			for i = 1, N do
				local a = (i + 0.5) * math.pi * 2 / N
				local d = Vector3.new(math.cos(a), 0, math.sin(a))
				floes[i] = { d = d, p = S.part({ size = Vector3.new(3.4, 0.6, 3.6), color = ice, mat = "Ice", transp = 0.1, life = 2 }) }
			end
			S.anim(0.18, function(a)
				for i = 1, N do
					local f = floes[i]
					if f.p.Parent then
						local edge = P + f.d * 1.2
						f.p.CFrame = CFrame.lookAt(edge, edge + f.d) * CFrame.Angles(1.2 * S.ease.back(a), 0, 0) * CFrame.new(0, 0.3, -1.8)
					end
				end
			end)
			S.shake(P, 1.2)
			S.fx("spikes", { pos = P, r = 5, c = ice })
			S.show("label", P + UP * 6, { tx = "CRASH!", c = ice, size = 1.2 })
			S.hit(me, P, 5.5, 11 * k, { knock = 14, up = 45, freeze = 0.9, fx = item.fx, bag = rec })
			G.after(0.9, function()
				for i = 1, N do
					if floes[i].p.Parent then
						S.fade(floes[i].p, 0.6)
					end
				end
			end, "lastroni")
		end, "rompighiaccio")
		G.after(2.2, function()
			me.busy = nil
		end, "rompighiaccio")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 40,
				pause = 2.2,
				next = G.now() + 0.6,
				fn = function(me, t)
					return lake(me, t, rec)
				end,
			}
		end,
	}
end
