-- PAURA (stella E, potere): l'aura che confonde resta. In piu' la luce attorno a te si spegne (fumo
-- scuro) e alle tue spalle cresce un'ombra enorme con due occhi rossi che si accendono. L'ombra si
-- piega in avanti sopra il cerchio viola (l'avviso) e fa "BUUUH!": chi c'e' dentro prende uno spavento,
-- urla "AAAH!" e scappa di corsa nella direzione opposta per 1,5 s, confuso. Poi l'ombra si sfalda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(25, 15, 35)
	local RED = Color3.fromRGB(255, 30, 30)
	local VIOLET = Color3.fromRGB(150, 70, 220)

	local function scare(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or VIOLET)
		local r = ((item.p and item.p.radius) or 12) * 1.3 * math.max(1, math.sqrt(item.size or 1))
		local dir = S.dir(u, ps.aim)
		-- le luci si abbassano
		S.show("smoke", u, { c = DARK, n = 10 })
		S.show("tint", u, { c = DARK, dur = 2 })
		-- l'ombra: un corpo scuro che cresce dietro di te, con due occhi rossi
		local shade = S.prop("blob", "ghost", { DARK, DARK }, 4)
		S.remove(shade, 3.2)
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 0.7, 0.6), color = Color3.new(0.2, 0, 0), life = 3.2 })
		end
		local lean = 0
		local sc = 1.6
		local H = 9
		S.loop(function(dt, t)
			if not (u.alive and u.root and shade.Parent) then
				S.remove(shade)
				return false
			end
			local base = S.ground(G.pos(u)) - dir * (2.5 - lean * 2)
			local cf = S.face(base, dir) * CFrame.Angles(-lean * 0.5, 0, 0)
			S.place(shade, cf + UP * (math.sin(t * 3) * 0.3))
			local head = cf * CFrame.new(0, sc * 0.75, -sc * 0.25)
			for i = 1, 2 do
				if eyes[i].Parent then
					eyes[i].CFrame = head * CFrame.new((i - 1.5) * sc * 0.2, 0, 0)
				end
			end
			return true
		end, 3.2)
		S.grow(shade, 0.4, H / 4, 0.9)
		S.anim(0.9, function(a)
			sc = 1.6 + (H - 1.6) * S.ease.back(a)
		end)
		S.say(u.model, "...", DARK, 0.6)
		-- gli occhi si accendono, uno alla volta, e compare il cerchio
		for i = 1, 2 do
			G.after(0.5 + i * 0.25, function()
				if eyes[i].Parent then
					eyes[i].Color = RED
					eyes[i].Material = Enum.Material.Neon
				end
			end, "occhio")
		end
		local center
		G.after(1, function()
			if not (u.alive and shade.Parent) then
				return
			end
			center = S.ground(G.pos(u))
			S.warn(center, r, 0.7, c)
			S.anim(0.7, function(a)
				lean = S.ease.inOut(a)
			end)
		end, "avviso paura")
		G.after(1.7, function()
			if not (u.alive and shade.Parent and center) then
				return
			end
			S.say(shade, "BUUUH!", RED, 1)
			S.show("shake", center, { r = r + 6, size = 0.6 })
			S.show("ring", center, { c = c, r = r, n = 2 })
			local n, list = S.hit(u, center, r, 7 * k, { knock = 20, fx = item.fx, bag = bag })
			for i = 1, #list do
				local o = list[i].u
				local away = G.flatDir(center, G.pos(o))
				S.status(o, "confuse", 1.5, 1, u)
				S.say(o.model, "AAAH!", Color3.new(1, 1, 1), 1)
				S.show("glyphs", o, { tx = "!!", c = RED, n = 6, mode = "up", dur = 1.2 })
				-- scappa: tre spinte di corsa all'indietro
				for j = 0, 2 do
					G.after(j * 0.5, function()
						if o.alive then
							G.knock(o, away * 55 + UP * 8)
						end
					end, "fuga")
				end
			end
			G.after(0.8, function()
				if shade.Parent then
					S.fx("poof", { pos = S.cf(shade).Position, r = 5, c = DARK })
					S.fade(shade, 0.6)
				end
			end, "ombra via")
		end, "spavento")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			scare(ps, item)
		end,
	}
end
