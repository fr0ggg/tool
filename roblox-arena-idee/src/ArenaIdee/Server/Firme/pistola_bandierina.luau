-- PISTOLA CON BANDIERINA (stella O, shoot): le bandierine che lasciano di sasso restano. Al primo colpo e
-- poi ogni tre la pistola-giocattolo fa "...clic?" e spara una bandierina minuscola che si pianta accanto
-- al nemico: "bang." Delusione. Ma dalla sua punta salta fuori una bandierina piu' grande, "BANG!!", e da
-- quella una bandierona gigante che vola in alto e ricade dritta sul nemico come un palo (il cerchio e'
-- l'avviso), si srotola e "BANG!!!": coriandoli dappertutto e il nemico resta di sasso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 50)
	local YELLOW = Color3.fromRGB(255, 215, 60)
	local POLE = Color3.fromRGB(240, 240, 240)
	local SIZES = { 1, 1.8, 3.4 }

	local function flags(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cY)
		local me = G.pos(u)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(me, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = S.ground(P - d * 2.5 + side * 3)
		local L = 3
		local fl = {}
		for i = 1, 3 do
			local s = SIZES[i]
			fl[i] = {
				pole = S.part({ size = Vector3.new(0.15 * s, 2 * s, 0.15 * s), color = POLE, transp = 1, life = L }),
				cloth = S.part({ size = Vector3.new(0.08, 0.9 * s, 1.5 * s), color = (i == 2) and cY or cR, mat = "Fabric", transp = 1, life = L }),
				base = F, s = s, g = 0, tilt = 0,
			}
		end
		local on = true
		S.loop(function(dt, t)
			if not on then
				return false
			end
			for i = 1, 3 do
				local f = fl[i]
				local h = 2 * f.s * f.g
				if f.pole.Parent and f.g > 0 then
					local cf = CFrame.lookAt(f.base, f.base + d) * CFrame.Angles(f.tilt, 0, 0)
					f.pole.Size = Vector3.new(0.15 * f.s, math.max(0.05, h), 0.15 * f.s)
					f.pole.CFrame = cf * CFrame.new(0, h / 2, 0)
					f.cloth.CFrame = cf * CFrame.new(0, h - 0.45 * f.s, 0.75 * f.s) * CFrame.Angles(0, math.sin(t * 9 + i) * 0.25, 0)
				end
			end
			return t < L
		end, L)
		local function rise(i, at)
			G.after(at, function()
				local f = fl[i]
				f.pole.Transparency = 0
				f.cloth.Transparency = 0
				S.anim(0.18, function(a)
					f.g = S.ease.back(a)
				end)
			end, "bandierina")
		end
		-- 1) la bandierina minuscola
		S.say(u.model, "...clic?", cY, 0.4)
		rise(1, 0.3)
		S.show("label", F + UP * 3, { tx = "bang.", c = cR, size = 0.4 })
		S.warn(P, 3.5, 0.65, c)
		-- 2) dalla punta ne esce una piu' grande
		G.after(0.65, function()
			fl[2].base = F + UP * 2 * SIZES[1]
		end, "bandierina")
		rise(2, 0.65)
		G.after(0.95, function()
			if not u.alive then
				return
			end
			S.show("label", F + UP * 7, { tx = "BANG!!", c = cY, size = 0.9 })
			S.hit(u, P, 3.5, 2 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = w })
			if e.alive then
				P = S.ground(G.pos(e))
			end
			S.warn(P, 4.5, 0.95, c)
		end, "bandierina")
		-- 3) la bandierona vola su e ricade dritta sul nemico
		G.after(1.15, function()
			local f = fl[3]
			f.g = 1
			f.pole.Transparency = 0
			f.cloth.Transparency = 0
			local from = F + UP * 6
			S.say(from + UP * 4, "BOING!", cR, 0.5)
			S.anim(0.75, function(a)
				local top = from:Lerp(P, a) + UP * (14 * math.sin(a * math.pi))
				f.base = top
				f.tilt = math.pi * (1 - a) * 2
			end)
		end, "bandierina")
		G.after(1.9, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 10, { tx = "BANG!!!", c = cR, size = 1.6 })
			S.show("confetti", P + UP * 5, { c = cR, c2 = cY, n = 14 })
			S.shake(P, 1)
			S.hit(u, P, 4.5, 7 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = w })
		end, "bandierina")
		G.after(2.5, function()
			for i = 1, 3 do
				S.fade(fl[i].pole, 0.3)
				S.fade(fl[i].cloth, 0.3)
			end
		end, "bandierina")
		G.after(L, function()
			on = false
		end, "bandierina")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			flags(ps, item, w)
		end,
	}
end
