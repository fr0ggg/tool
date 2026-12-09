-- POLIMORFISMO (stella H, trasformazione): diventi la solita pozza viva che scivola sotto i colpi, ma
-- un pezzo di te si stacca e salta accanto al nemico: e' una goccia rosa che cambia forma tre volte.
-- Prima un PUGNO gigante che parte dritto, poi un RICCIO di spine che punge tutt'attorno, infine
-- un'INCUDINE che gli cade in testa (ogni forma ha il suo cerchio). Poi "BLOP!" e torna da te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 200)

	local function morph(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local c2 = item.colors[2] or c
		local goo = S.part({ shape = "Ball", size = Vector3.new(2, 1.6, 2), cf = CFrame.new(G.pos(u)), color = c, mat = "Glass", transp = 0.15, life = 4.4 })
		local parts, st = {}, {}
		local function clear()
			for i = 1, #parts do
				S.remove(parts[i])
			end
			parts = {}
		end
		local function jelly(spec)
			spec.color, spec.mat = spec.color or c, "Glass"
			local p = S.part(spec)
			parts[#parts + 1] = p
			return p
		end
		local function foe()
			local e = S.enemy(u, 50)
			return S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		end
		-- una forma: fumetto e cerchio subito, colpo dopo "t" secondi nello stesso punto
		local function form(name, P, r, t, dmg, opts, label)
			S.say(goo, name, c, 0.6)
			S.warn(P, r, t, c)
			G.after(t, function()
				if u.alive then
					S.show("label", P + UP * 5, { tx = label, c = c, size = 0.9 })
					opts.fx, opts.bag = item.fx, bag
					S.hit(u, P, r, dmg * k, opts)
				end
			end, "polimorfismo")
		end
		S.say(u.model, "BLOB!", c, 0.6)
		S.seq({
			{ 0.2, function()
				local P = foe()
				local d = G.flatDir(G.pos(u), P)
				st.d = (d.Magnitude > 0.5) and d or S.dir(u, ps.aim)
				st.G = S.ground(P - st.d * 3.5)
				S.fly(goo, goo.Position, st.G + UP, 0.4, 6)
			end },
			-- 1) PUGNO: si carica all'indietro e parte dritto
			{ 0.65, function()
				if not (u.alive and goo.Parent) then
					return
				end
				local P = foe()
				local from = st.G + UP * 1.5
				local d = G.flatDir(from, P)
				local reach = ((P + UP * 1.5) - from).Magnitude
				local fist = jelly({ size = Vector3.new(2.4, 2.4, 2.4) })
				local arm = jelly({ shape = "Cylinder", size = Vector3.new(1, 1.2, 1.2), transp = 0.2 })
				form("PUGNO!", P, 3, 0.62, 5, { knock = 35 }, "POW!")
				S.anim(0.62, function(a)
					local ext = (a < 0.8) and (1.2 - 0.8 * math.sin(a / 0.8 * math.pi)) or (1.2 + reach * (a - 0.8) / 0.2)
					local tip = from + d * ext
					if fist.Parent then
						fist.CFrame = S.face(tip, d)
						arm.Size = Vector3.new(math.max(1, ext), 1.2, 1.2)
						arm.CFrame = S.face((from + tip) / 2, d) * CFrame.Angles(0, math.pi / 2, 0)
					end
				end)
			end },
			-- 2) RICCIO: le spine crescono e scattano fuori
			{ 1.45, function()
				clear()
				if not (u.alive and goo.Parent) then
					return
				end
				local C = st.G + UP
				for i = 1, 8 do
					jelly({ shape = "Cylinder", size = Vector3.new(0.5, 0.4, 0.4), color = c2 })
				end
				form("RICCIO!", st.G, 5.5, 0.6, 4, { knock = 20 }, "PIC PIC!")
				S.anim(0.6, function(a)
					local len = (a < 0.85) and (0.6 + 0.4 * a) or (0.6 + 4.5 * (a - 0.85) / 0.15)
					for i = 1, #parts do
						local dd = Vector3.new(math.cos(i * math.pi / 4), 0.3, math.sin(i * math.pi / 4)).Unit
						if parts[i].Parent then
							parts[i].Size = Vector3.new(len, 0.4, 0.4)
							parts[i].CFrame = CFrame.lookAt(C + dd * (0.9 + len / 2), C + dd * 3) * CFrame.Angles(0, math.pi / 2, 0)
						end
					end
				end, function()
					S.fx("spikes", { c = c, pos = st.G, r = 5 })
				end)
			end },
			-- 3) INCUDINE: sale sopra il nemico e piomba giu'
			{ 2.15, function()
				clear()
				if not (u.alive and goo.Parent) then
					return
				end
				local P = foe()
				form("INCUDINE!", P, 3.5, 0.75, 6, { knock = 10, stun = 0.7 }, "TONK!")
				S.fly(goo, goo.Position, P + UP * 11, 0.3, 3, function()
					goo.Transparency = 1
					local top = jelly({ size = Vector3.new(3.4, 1.2, 1.8) })
					local foot = jelly({ size = Vector3.new(2, 1.4, 1.4), color = c2 })
					S.anim(0.45, function(a)
						local y = (a < 0.6) and 11 or 11 * (1 - ((a - 0.6) / 0.4) ^ 2)
						if top.Parent then
							top.CFrame = S.face(P + UP * (y + 2), st.d)
							foot.CFrame = S.face(P + UP * (y + 0.7), st.d)
						end
					end, function()
						S.fx("thud", { pos = P, r = 4 })
						S.shake(P, 0.5)
					end)
				end)
			end },
			-- torna da te
			{ 3.4, function()
				clear()
				if goo.Parent then
					goo.Transparency = 0.15
					S.say(goo, "BLOP!", c, 0.5)
					S.fly(goo, goo.Position, G.pos(u), 0.5, 5, function()
						S.remove(goo)
					end)
				end
			end },
		})
		G.after(4.3, clear)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			morph(ps, item)
		end,
	}
end
